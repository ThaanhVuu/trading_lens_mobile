import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:pointycastle/export.dart';

/// Generates RFC 9449 `DPoP` proofs signed with EC P-256 (`ES256`) matching
/// `identity`'s `DpopVerifierAdapter`.
class DpopSigner {
  DpopSigner(this._kv);

  static const _keyStorageKey = 'dpop_es256_keypair_v1';
  static final ECDomainParameters _domain = ECCurve_secp256r1();

  final SecureKvStore _kv;
  ECPrivateKey? _privateKey;
  ECPublicKey? _publicKey;
  Map<String, String>? _publicJwk;

  Future<void> _ensureKeyPair() async {
    if (_privateKey != null && _publicKey != null && _publicJwk != null) {
      return;
    }

    final saved = await _kv.read(_keyStorageKey);
    if (saved != null && saved.isNotEmpty) {
      final map = jsonDecode(saved) as Map<String, dynamic>;
      final d = _bytesToBigInt(_base64UrlDecode(map['d'] as String));
      final xBytes = _base64UrlDecode(map['x'] as String);
      final yBytes = _base64UrlDecode(map['y'] as String);
      final x = _bytesToBigInt(xBytes);
      final y = _bytesToBigInt(yBytes);
      final q = _domain.curve.createPoint(x, y);
      _privateKey = ECPrivateKey(d, _domain);
      _publicKey = ECPublicKey(q, _domain);
      _publicJwk = {
        'kty': 'EC',
        'crv': 'P-256',
        'x': _base64UrlNoPad(_bigIntTo32Bytes(x)),
        'y': _base64UrlNoPad(_bigIntTo32Bytes(y)),
      };
      return;
    }

    final secureRandom = _createFortunaRandom();
    final keyGen = ECKeyGenerator()
      ..init(
        ParametersWithRandom(ECKeyGeneratorParameters(_domain), secureRandom),
      );
    final pair = keyGen.generateKeyPair();
    final priv = pair.privateKey;
    final pub = pair.publicKey;
    final q = pub.Q!;
    final xB64 = _base64UrlNoPad(_bigIntTo32Bytes(q.x!.toBigInteger()!));
    final yB64 = _base64UrlNoPad(_bigIntTo32Bytes(q.y!.toBigInteger()!));
    final dB64 = _base64UrlNoPad(_bigIntTo32Bytes(priv.d!));

    _privateKey = priv;
    _publicKey = pub;
    _publicJwk = {'kty': 'EC', 'crv': 'P-256', 'x': xB64, 'y': yB64};

    await _kv.write(
      _keyStorageKey,
      jsonEncode({'d': dB64, 'x': xB64, 'y': yB64}),
    );
  }

  /// Strips query & fragment from [uri] per RFC 9449 §4.2 (`htu`).
  static String normalizeHtu(Uri uri) {
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
    ).toString();
  }

  Future<String> createProof({
    required String method,
    required Uri uri,
    String? accessToken,
  }) async {
    await _ensureKeyPair();

    final header = {'typ': 'dpop+jwt', 'alg': 'ES256', 'jwk': _publicJwk!};
    final nowSeconds = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final payload = {
      'jti': _randomJti(),
      'htm': method.toUpperCase(),
      'htu': normalizeHtu(uri),
      'iat': nowSeconds,
      // RFC 9449 §4.2: bắt buộc khi gửi kèm access token.
      if (accessToken != null)
        'ath': _base64UrlNoPad(
          SHA256Digest().process(Uint8List.fromList(ascii.encode(accessToken))),
        ),
    };

    final encodedHeader = _base64UrlNoPad(utf8.encode(jsonEncode(header)));
    final encodedPayload = _base64UrlNoPad(utf8.encode(jsonEncode(payload)));
    final signingInput = '$encodedHeader.$encodedPayload';

    // RFC 6979 deterministic ECDSA with SHA-256 (ES256)
    final signer = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
      ..init(true, PrivateKeyParameter<ECPrivateKey>(_privateKey!));
    final sig = signer.generateSignature(
      Uint8List.fromList(utf8.encode(signingInput)),
    ) as ECSignature;

    // RFC 7518 §3.4: raw 64-byte R || S (each fixed 32-byte unsigned big-endian)
    final rBytes = _bigIntTo32Bytes(sig.r);
    final sBytes = _bigIntTo32Bytes(sig.s);
    final rawSig = Uint8List(64)
      ..setRange(0, 32, rBytes)
      ..setRange(32, 64, sBytes);

    return '$signingInput.${_base64UrlNoPad(rawSig)}';
  }

  /// Exposes public JWK map for tests and diagnostics (never contains `d`).
  Future<Map<String, String>> publicJwk() async {
    await _ensureKeyPair();
    return Map.unmodifiable(_publicJwk!);
  }

  static FortunaRandom _createFortunaRandom() {
    final rng = Random.secure();
    final seed = Uint8List.fromList(List.generate(32, (_) => rng.nextInt(256)));
    return FortunaRandom()..seed(KeyParameter(seed));
  }

  static String _randomJti() {
    final rng = Random.secure();
    final bytes = Uint8List.fromList(
      List.generate(16, (_) => rng.nextInt(256)),
    );
    return _base64UrlNoPad(bytes);
  }

  static Uint8List _bigIntTo32Bytes(BigInt value) {
    final hex = value.toRadixString(16).padLeft(64, '0');
    final trimmed = hex.length > 64 ? hex.substring(hex.length - 64) : hex;
    final out = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      out[i] = int.parse(trimmed.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return out;
  }

  static BigInt _bytesToBigInt(Uint8List bytes) {
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return BigInt.parse(hex, radix: 16);
  }

  static String _base64UrlNoPad(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');

  static Uint8List _base64UrlDecode(String input) {
    final normalized = base64Url.normalize(input);
    return Uint8List.fromList(base64Url.decode(normalized));
  }
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:byte_trading_mobile/core/auth/dpop_signer.dart';
import 'package:byte_trading_mobile/core/auth/secure_kv_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';

void main() {
  test(
    'DpopSigner produces valid ES256 RFC 9449 proof with 64-byte raw R||S',
    () async {
      final signer = DpopSigner(InMemoryKvStore());
      final uri = Uri.parse(
        'http://localhost:8000/identity/auth/login?foo=bar#baz',
      );

      final proof = await signer.createProof(method: 'post', uri: uri);
      final parts = proof.split('.');
      expect(parts.length, 3);

      final header = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[0]))),
      ) as Map<String, dynamic>;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;
      final sigBytes = base64Url.decode(base64Url.normalize(parts[2]));

      expect(header['typ'], 'dpop+jwt');
      expect(header['alg'], 'ES256');
      final jwk = header['jwk'] as Map<String, dynamic>;
      expect(jwk['kty'], 'EC');
      expect(jwk['crv'], 'P-256');
      expect(jwk.containsKey('d'), isFalse);
      expect(
        base64Url.decode(base64Url.normalize(jwk['x'] as String)).length,
        32,
      );
      expect(
        base64Url.decode(base64Url.normalize(jwk['y'] as String)).length,
        32,
      );

      expect(payload['htm'], 'POST');
      expect(payload['htu'], 'http://localhost:8000/identity/auth/login');
      expect(payload['jti'], isA<String>());
      expect(payload['iat'], isA<int>());
      expect(sigBytes.length, 64);

      // Cryptographically verify R||S against public JWK
      final domain = ECCurve_secp256r1();
      BigInt toBigInt(List<int> b) => BigInt.parse(
        b.map((e) => e.toRadixString(16).padLeft(2, '0')).join(),
        radix: 16,
      );
      final q = domain.curve.createPoint(
        toBigInt(base64Url.decode(base64Url.normalize(jwk['x'] as String))),
        toBigInt(base64Url.decode(base64Url.normalize(jwk['y'] as String))),
      );
      final verifier = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
        ..init(false, PublicKeyParameter<ECPublicKey>(ECPublicKey(q, domain)));
      final ok = verifier.verifySignature(
        Uint8List.fromList(utf8.encode('${parts[0]}.${parts[1]}')),
        ECSignature(
          toBigInt(sigBytes.sublist(0, 32)),
          toBigInt(sigBytes.sublist(32, 64)),
        ),
      );
      expect(ok, isTrue);
    },
  );
}

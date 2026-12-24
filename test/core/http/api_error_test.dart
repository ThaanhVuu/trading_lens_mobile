import 'package:byte_trading_mobile/core/http/api_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiError.tryParse', () {
    test('parses java-core ErrorBody shape', () {
      final err = ApiError.tryParse({
        'errors': [
          {'code': 'auth.invalid_credentials', 'message': 'Bad credentials'},
          {'code': 'common.required', 'message': 'Password required'},
        ],
      });
      expect(err, isNotNull);
      expect(err!.code, 'auth.invalid_credentials');
      expect(err.messages, ['Bad credentials', 'Password required']);
    });

    test('parses legacy single error shape', () {
      final err = ApiError.tryParse({
        'code': 'auth.unauthorized',
        'message': 'Unauthorized',
      });
      expect(err, isNotNull);
      expect(err!.code, 'auth.unauthorized');
      expect(err.messages, ['Unauthorized']);
    });

    test('returns null on unknown payload', () {
      expect(ApiError.tryParse('oops'), isNull);
      expect(ApiError.tryParse({'foo': 'bar'}), isNull);
    });
  });
}

import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));

  ApiException error({String? retryAfter}) {
    final options = RequestOptions();
    return ApiException.fromDio(
      DioException.badResponse(
        statusCode: 429,
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 429,
          headers: Headers.fromMap({
            if (retryAfter != null) 'retry-after': [retryAfter],
          }),
          data: {
            'errors': [
              {'code': 'auth.too_many_attempts', 'message': 'raw'},
            ],
          },
        ),
      ),
    );
  }

  test('nói rõ phải chờ bao nhiêu phút', () {
    expect(
      vi.apiErrorText(error(retryAfter: '300').l10nKey),
      'Bạn đã thử quá nhiều lần. Hãy thử lại sau 5 phút.',
    );
    expect(
      vi.apiErrorText(error().l10nKey),
      'Bạn đã thử quá nhiều lần. Hãy đợi một lúc rồi thử lại.',
    );
    expect(vi.apiErrorText('network'), vi.apiError('network'));
  });
}

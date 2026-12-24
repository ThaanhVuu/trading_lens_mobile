import 'package:freezed_annotation/freezed_annotation.dart';

class SecondsConverter implements JsonConverter<Duration, int> {
  const SecondsConverter();
  @override
  Duration fromJson(int json) => Duration(seconds: json);
  @override
  int toJson(Duration object) => object.inSeconds;
}

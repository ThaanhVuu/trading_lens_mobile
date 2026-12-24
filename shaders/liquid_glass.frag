#include <flutter/runtime_effect.glsl>

// Khúc xạ của tấm kính: ở dải sát mép, điểm ảnh được lấy từ sâu bên trong hơn
// nên nội dung phía sau bị phóng và bẻ cong như qua mép thấu kính.
uniform vec2 u_size;    // kích thước ảnh nền, engine tự gán
uniform vec4 u_rect;    // tấm kính trên màn hình (px): trái, trên, rộng, cao
uniform float u_band;   // bề rộng dải mép bị bẻ cong (px)
uniform float u_shift;  // độ lệch lớn nhất (px)
uniform sampler2D u_backdrop;

out vec4 frag_color;

// Khoảng cách có dấu tới viên thuốc (âm là ở trong).
float pill(vec2 p, vec2 half_size) {
  float r = min(half_size.x, half_size.y);
  vec2 q = abs(p) - half_size + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec4 sampleAt(vec2 coord) {
  vec2 uv = clamp(coord / u_size, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(u_backdrop, uv);
}

void main() {
  vec2 coord = FlutterFragCoord().xy;
  vec2 half_size = u_rect.zw * 0.5;
  vec2 p = coord - u_rect.xy - half_size;
  float inside = -pill(p, half_size);

  float t = 1.0 - clamp(inside / u_band, 0.0, 1.0);
  vec2 normal = normalize(vec2(
      pill(p + vec2(1.0, 0.0), half_size) - pill(p - vec2(1.0, 0.0), half_size),
      pill(p + vec2(0.0, 1.0), half_size) - pill(p - vec2(0.0, 1.0), half_size))
      + vec2(1e-5));
  vec2 offset = -normal * u_shift * t * t;

  // Tách nhẹ kênh đỏ và xanh ở mép, như tán sắc qua kính.
  vec4 base = sampleAt(coord + offset);
  float red = sampleAt(coord + offset * 1.12).r;
  float blue = sampleAt(coord + offset * 0.88).b;
  frag_color = vec4(red, base.g, blue, base.a);
}

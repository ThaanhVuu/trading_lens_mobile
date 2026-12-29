#include <flutter/runtime_effect.glsl>

precision highp float;

// Mặt kính của thẻ và nút: lấy nền màn hình ngay phía sau, bẻ cong ở mép, phủ màu kính
// rồi thêm viền sáng. Nền là ảnh dựng sẵn nên không cần BackdropFilter cho từng thẻ.
uniform vec2 u_size;     // kích thước mặt kính
uniform vec2 u_origin;   // góc trên trái của mặt kính trên nền
uniform vec2 u_ground;   // kích thước nền
uniform vec4 u_tint;     // màu kính, a là độ đậm
uniform float u_radius;
uniform float u_glow;    // độ sáng của viền
uniform float u_lift;    // sáng thêm: nút, lúc đang ấn
uniform sampler2D u_sharp;
uniform sampler2D u_soft;

out vec4 frag_color;

float box(vec2 p, vec2 half_size) {
  vec2 q = abs(p) - half_size + u_radius;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - u_radius;
}

vec3 ground(vec2 p, float clear) {
  vec2 uv = clamp((p + u_origin) / u_ground, 0.002, 0.998);
  return mix(texture(u_soft, uv).rgb, texture(u_sharp, uv).rgb, clear);
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec2 half_size = u_size * 0.5;
  vec2 c = p - half_size;
  float d = box(c, half_size);
  vec2 e = vec2(0.75, 0.0);
  vec2 n = vec2(box(c + e.xy, half_size) - box(c - e.xy, half_size),
                box(c + e.yx, half_size) - box(c - e.yx, half_size));
  n /= max(length(n), 0.001);

  float band = min(22.0, min(half_size.x, half_size.y) * 0.62);
  float t = clamp(1.0 + d / band, 0.0, 1.0);
  float shift = 42.0 * (1.0 - sqrt(max(0.0, 1.0 - t * t * t * t)));
  float clear = 0.12 + 0.5 * t;

  // Ba kênh màu lệch nhau một chút, như tán sắc ở mép kính.
  vec3 color = vec3(ground(p - n * shift * 0.93, clear).r,
                    ground(p - n * shift, clear).g,
                    ground(p - n * shift * 1.07, clear).b);
  color = mix(color, u_tint.rgb, u_tint.a);
  color = mix(color, vec3(1.0), u_lift);

  // Viền bắt sáng ở góc trên trái và dưới phải, ngả theo màu nền chỗ đó.
  float facing = abs(dot(n, normalize(vec2(-0.55, -0.83))));
  float rim = 0.2 + 0.75 * facing * facing;
  float line = 1.0 - smoothstep(0.6, 1.6, -d);
  vec3 light = ground(p - n * (shift + 10.0), 0.6) * 0.8 + 0.42;
  color += light * u_glow * (line * rim + 0.1 * t * t * t * (0.4 + rim));
  frag_color = vec4(min(color, vec3(1.0)), 1.0);
}

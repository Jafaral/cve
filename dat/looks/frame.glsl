// frame.glsl - the last touch to a frame: smooth edges, a glow around
// lamps and windows, slightly darker corners.  amount is how strong the
// glow is; with 0 only the edges are done.  2 more for each hundredth that
// the picture is darker.

float bright(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

vec4 screen(vec4 color, vec2 at)
{
   vec2 px = 1.0 / size;
   vec3 c = color.rgb;

   // edges: blend along them (after FXAA by Timothy Lottes)
   float m = bright(c);
   float nw = bright(frame(at + vec2(-1, 1) * px).rgb);
   float ne = bright(frame(at + vec2(1, 1) * px).rgb);
   float sw = bright(frame(at + vec2(-1, -1) * px).rgb);
   float se = bright(frame(at + vec2(1, -1) * px).rgb);
   float least = min(m, min(min(nw, ne), min(sw, se)));
   float most = max(m, max(max(nw, ne), max(sw, se)));
   if (most - least > max(0.04, most * 0.10)) {
      vec2 d = vec2(-((nw + ne) - (sw + se)), (nw + sw) - (ne + se));
      float ease = max((nw + ne + sw + se) * 0.03125, 0.0078);
      d *= 1.0 / (min(abs(d.x), abs(d.y)) + ease);
      d = clamp(vec2(d.x, -d.y), -6.0, 6.0) * px;
      vec3 a = 0.5 * (frame(at + d * (1.0 / 3.0 - 0.5)).rgb +
                      frame(at + d * (2.0 / 3.0 - 0.5)).rgb);
      vec3 b = 0.5 * a + 0.25 * (frame(at - 0.5 * d).rgb + frame(at + 0.5 * d).rgb);
      float lb = bright(b);
      c = lb < least || lb > most ? a : b;
   }

   float dark = floor(amount / 2.0) / 100.0;
   if (mod(amount, 2.0) > 0.0) {
      vec3 sum = vec3(0);
      float turn = 6.2832 * fract(sin(dot(at * size, vec2(12.9898, 78.233))) * 43758.5);
      for (int i = 0; i < 18; i++) {
         float r = (float(i) + 0.5) / 18.0, a = float(i) * 2.39996 + turn * 0.35;
         vec2 o = vec2(cos(a), sin(a)) * r * 0.085;
         o.x *= size.y / size.x;
         vec3 s = frame(at + o).rgb;
         sum += s * smoothstep(0.93, 1.0, bright(s)) * (1.0 - r);
      }
      c += sum / 9.0 * 0.20 * (1.0 - 0.6 * c);
      vec2 q = at - 0.5;
      c *= 1.0 - 0.36 * dot(q, q);
      c = mix(vec3(bright(c)), c, 1.07);
   }
   c *= 1.0 - dark;
   c += (fract(sin(dot(at * size, vec2(39.346, 11.135))) * 28001.8) - 0.5) / 255.0;
   return vec4(c, 1.0);
}

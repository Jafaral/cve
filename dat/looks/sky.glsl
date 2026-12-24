// sky.glsl - the sky, and what light it gives at the hour of the day.
// It stands before surface.glsl; see src/client/looks.icn.

uniform vec4 sunat;            // the way to the sun; w: the weather, three in one

// how much of the sky is covered, how wet it is, and how much snow lies there;
// see src/client/weather.icn
float cover() { return fract(sunat.w) / 0.996; }
float wet() { return mod(floor(sunat.w), 201.0) / 200.0; }
float white() { return floor(sunat.w / 201.0) / 200.0; }

// 1 in the day, 0 at night
float day() { return smoothstep(-0.10, 0.30, sunat.y); }

// what the sun gives: white at noon, red when it is low
vec3 sunlight() {
   vec3 c = mix(vec3(1.0, 0.36, 0.12), vec3(1.0, 0.72, 0.42),
                smoothstep(0.0, 0.25, sunat.y));
   c = mix(c, vec3(1.0, 0.92, 0.78), smoothstep(0.2, 0.55, sunat.y));
   return c * smoothstep(-0.02, 0.14, sunat.y) * (1.0 - 0.95 * cover());
}

// what a window lets in from the sky
vec3 skylight() {
   vec3 c = mix(vec3(0.016, 0.024, 0.055), vec3(0.80, 0.91, 1.0), day());
   float low = smoothstep(-0.12, 0.06, sunat.y) * (1.0 - smoothstep(0.1, 0.5, sunat.y));
   c = mix(c, vec3(0.85, 0.52, 0.42) * max(day(), 0.2), 0.55 * low);
   // clouds let through less, and take the colors away
   return mix(c, vec3(0.90, 0.95, 1.0) * dot(c, vec3(0.3, 0.5, 0.2)) *
                 (1.0 - 0.25 * wet() + 0.20 * white()), cover());
}

float shash(vec2 p) {
   p = fract(p * vec2(123.34, 456.21));
   p += dot(p, p + 45.32);
   return fract(p.x * p.y);
}
float snoise(vec2 p) {
   vec2 i = floor(p), f = fract(p);
   f = f * f * (3.0 - 2.0 * f);
   return mix(mix(shash(i), shash(i + vec2(1, 0)), f.x),
              mix(shash(i + vec2(0, 1)), shash(i + vec2(1, 1)), f.x), f.y);
}
float clouds(vec2 p) {
   float v = 0.0, a = 0.5;
   for (int i = 0; i < 5; i++) {
      v += a * snoise(p);
      p = mat2(1.6, 1.2, -1.2, 1.6) * p + 3.7;
      a *= 0.5;
   }
   return v;
}

vec3 skycolor(vec3 d, float t) {
   float up = max(d.y, 0.0), s = sunat.y, D = day();
   vec3 sun = normalize(sunat.xyz);
   float toward = max(dot(d, sun), 0.0);

   vec3 top = mix(vec3(0.010, 0.016, 0.045), vec3(0.13, 0.30, 0.66), D);
   vec3 rim = mix(vec3(0.030, 0.042, 0.085), vec3(0.60, 0.76, 0.92), D);
   // the glow of a low sun, along the horizon and most near the sun
   float low = smoothstep(-0.22, 0.04, s) * (1.0 - smoothstep(0.12, 0.48, s));
   rim = mix(rim, vec3(0.98, 0.48, 0.20), low * (0.35 + 0.65 * pow(toward, 3.0)));
   top = mix(top, vec3(0.22, 0.20, 0.42), low * 0.55);
   vec3 c = mix(rim, top, 1.0 - pow(1.0 - up, 2.6));

   // stars, and a moon
   float night = 1.0 - smoothstep(-0.16, 0.05, s);
   if (night > 0.0 && d.y > 0.0) {
      vec2 q = d.xz / (0.35 + d.y) * 95.0, id = floor(q);
      float h = shash(id);
      vec2 f = fract(q) - 0.5 - 0.6 * (vec2(shash(id + 7.0), shash(id + 19.0)) - 0.5);
      float glint = 0.75 + 0.25 * sin(t * (1.0 + 3.0 * h) + 40.0 * h);
      c += vec3(0.9, 0.95, 1.0) * night * step(0.955, h) * glint *
           (1.0 - smoothstep(0.02, 0.16, length(f))) * smoothstep(0.02, 0.25, d.y) *
           (0.3 + 0.9 * fract(h * 57.0));
      float m = dot(d, normalize(vec3(-0.45, 0.42, 0.79)));
      c += night * (vec3(0.95, 0.93, 0.85) * smoothstep(0.99955, 0.99965, m) *
                    (0.75 + 0.25 * snoise(d.xy * 90.0)) +
                    vec3(0.10, 0.12, 0.18) * pow(max(m, 0.0), 60.0));
   }
   // the sun
   c += sunlight() * (3.0 * smoothstep(0.9994, 0.9997, toward) +
                      0.35 * pow(toward, 220.0) + 0.16 * pow(toward, 12.0));

   // two layers of clouds that drift
   if (d.y > 0.015) {
      vec2 p = d.xz / (d.y + 0.12) * 0.85 + vec2(0.012, 0.005) * t;
      float v = clouds(p), thick = smoothstep(0.50, 0.78, v);
      float edge = clouds(p + 0.22 * sun.xz) - v;   // the side to the sun
      vec3 lit = mix(vec3(0.050, 0.058, 0.090), vec3(1.0, 1.0, 1.0), D);
      lit = mix(lit, vec3(1.0, 0.56, 0.38), low * 0.85);
      vec3 shade = lit * mix(vec3(0.55, 0.60, 0.72), vec3(0.45, 0.40, 0.55), low);
      vec3 cloud = mix(shade, lit, clamp(0.55 - 2.2 * edge, 0.0, 1.0));
      c = mix(c, cloud, thick * 0.88 * smoothstep(0.015, 0.16, d.y));
   }
   if (cover() > 0.0) {        // one cloud over everything
      vec2 p = d.xz / (up + 0.25) * 0.7 + vec2(0.020, 0.008) * t;
      float v = clouds(p) * smoothstep(0.0, 0.25, up) + 0.5 * (1.0 - smoothstep(0.0, 0.25, up));
      vec3 gray = mix(vec3(0.020, 0.023, 0.034), vec3(0.62, 0.66, 0.71), D) *
                  (1.0 - 0.32 * wet() + 0.12 * white());
      gray = mix(gray, gray * vec3(1.15, 0.92, 0.86), low);
      c = mix(c, gray * (0.62 + 0.76 * v) * (1.0 - 0.18 * up), cover());
   }
   return c;
}

// bake.glsl - the pictures of people.icn, drawn into one.
//
// amount 1: the color of the picture; 2: its alpha, as a gray; 3: its color
// where it is not clear, laid over what is there.  How the color changes is
// told by the uniforms.
// 4: the skin, with its fine detail made clearer; 5: folds, from the picture of
// the normals of the clothes, where the texture coordinates tell how much right
// and up in it are up in the world; 6: the shade over all; 7: how light it is.
uniform vec3 dye;       // the color it is given, if dye.r >= 0
uniform vec2 level;     // how bright the picture is on average, below 0 if what is
                        // blue is left alone; how much of its contrast is left
uniform sampler2D other;
uniform vec4 grade;     // red, green, blue, and how much color is left

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vnoise(vec2 p) {
   vec2 i = floor(p), f = fract(p);
   f = f * f * (3.0 - 2.0 * f);
   return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
              mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// how high thin cloth lies that hangs loosely: soft ridges that bend
float cloth(vec2 p) {
   vec2 w = vec2(vnoise(p * 5.0), vnoise(p * 5.0 + 9.0)) * 0.30;
   float a = 2.0 * vnoise((p + w) * vec2(9.0, 7.0)) - 1.0;
   float b = 2.0 * vnoise((p - w) * vec2(17.0, 21.0) + 3.0) - 1.0;
   a = 1.0 - sqrt(a * a + 0.03); b = 1.0 - sqrt(b * b + 0.03);
   return 0.0070 * a * a + 0.0020 * b * b;
}

vec4 surface(vec4 color)
{
   vec4 t = albedo;
   int kind = int(amount + 0.5);
   if (kind == 7) return vec4(vec3(texcoord.x), 1.0);
   if (kind == 6) {
      float dark = 1.0 - smoothstep(0.12, 0.80, t.r);
      bool skin = (scene.x / -scene.z + 1.0) * 512.0 < grade.x;
      // light that gets into skin comes out red
      vec2 at = vec2(scene.x / -scene.z + 1.0, 1.0 - scene.y / -scene.z) * 512.0;
      bool eyes = at.y > 704.0 && at.x > 600.0;
      return vec4(skin ? vec3(0.20, 0.06, 0.03) : vec3(0.0), (eyes ? 0.2 : skin ? 0.42 : 0.62) * dark);
   }
   if (kind == 5) {
      vec2 at = vec2(scene.x / -scene.z + 1.0, 1.0 - scene.y / -scene.z) * 512.0;
      vec2 uv = (at - grade.xy) / grade.zw;
      vec3 n = texture(other, vec2(uv.x, 1.0 - uv.y), 1.5).rgb * 2.0 - 1.0;
      // where the picture has no folds
      float rich = 0.0;
      for (int i = 0; i < 16; i++) {
         vec2 q = uv + 0.05 * (vec2(i % 4, i / 4) - 1.5);
         rich += length(textureLod(other, vec2(q.x, 1.0 - q.y), 3.0).rg * 2.0 - 1.0) / 16.0;
      }
      float bare = 1.0 - smoothstep(0.02, 0.06, rich);
      const float e = 0.004;
      float h = cloth(uv);
      n.xy += bare * vec2(h - cloth(uv + vec2(e, 0)), cloth(uv + vec2(0, e)) - h) / e;
      n = normalize(n);
      float up = dot(n.xy, texcoord), steep = 1.0 - n.z;
      float s = 1.0 + level.x * (1.5 * up - 1.2 * steep);
      return s < 1.0 ? vec4(vec3(0), min(1.0 - s, 0.75)) : vec4(vec3(1), min(0.45 * (s - 1.0), 0.4));
   }
   if (kind == 4) {
      vec3 soft = textureLod(other, texcoord, 4.5).rgb;
      t.rgb = clamp(t.rgb + 0.45 * (t.rgb - soft), 0.0, 1.0);
   }
   if (kind == 2) return vec4(vec3(t.a), 1.0);
   float l = dot(t.rgb, vec3(0.30, 0.59, 0.11));
   vec3 c = mix(vec3(l), t.rgb, grade.a) * grade.rgb;
   // jeans beside a striped shirt stay as they are
   bool jeans = level.x < 0.0 && t.b > t.r * 1.2 && l > 0.1;
   if (dye.r >= 0.0 && !jeans) c = dye * pow(l / abs(level.x), level.y);
   if (kind == 3 && t.a < 0.004) discard;
   return vec4(clamp(c, 0.0, 1.0), kind == 3 ? t.a : 1.0);
}

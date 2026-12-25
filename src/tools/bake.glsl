// bake.glsl - the pictures of people.icn, drawn into one.
//
// amount 1: the color of the picture; 2: its alpha, as a gray; 3: its color
// where it is not clear, laid over what is there.  How the color changes is
// told by the uniforms.
uniform vec3 dye;       // the color it is given, if dye.r >= 0
uniform vec2 level;     // how bright the picture is on average, below 0 if what is
                        // blue is left alone; how much of its contrast is left
uniform vec4 grade;     // red, green, blue, and how much color is left

vec4 surface(vec4 color)
{
   vec4 t = albedo;
   int kind = int(amount + 0.5);
   if (kind == 2) return vec4(vec3(t.a), 1.0);
   float l = dot(t.rgb, vec3(0.30, 0.59, 0.11));
   vec3 c = mix(vec3(l), t.rgb, grade.a) * grade.rgb;
   // jeans beside a striped shirt stay as they are
   bool jeans = level.x < 0.0 && t.b > t.r * 1.2 && l > 0.1;
   if (dye.r >= 0.0 && !jeans) c = dye * pow(l / abs(level.x), level.y);
   if (kind == 3 && t.a < 0.004) discard;
   return vec4(clamp(c, 0.0, 1.0), kind == 3 ? t.a : 1.0);
}

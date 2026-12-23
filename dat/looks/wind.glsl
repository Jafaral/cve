// wind.glsl - leaves and grass bend in the wind.  It stands before
// surface.glsl for the plants.

// Many plants in one mesh have the height above the foot of each in
// texcoord.x, and -9 beside it.

vec3 shape(vec3 p)
{
   float up = texcoord.y < -8.0 ? texcoord.x : p.y;
   up = amount > 18.5 ? up * up * 14.0 : 0.25 * up;
   vec2 at = scene.xz;
   float gust = 0.6 + 0.4 * sin(time * 0.7 + at.x * 0.25);
   p.x += up * gust * (0.045 * sin(time * 1.9 + at.x * 1.3 + at.y * 0.7) +
                       0.015 * sin(time * 5.1 + p.z * 6.0 + p.y * 3.0));
   p.z += up * gust * 0.030 * sin(time * 1.5 + at.y * 1.1);
   return p;
}

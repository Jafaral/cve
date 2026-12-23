// wind.glsl - leaves and grass bend in the wind.  It stands
// after surface.glsl for the plants.

// Many plants in one mesh have the height above the foot of each in
// texcoord.x, and -9 beside it.  A tree has there what says where it stands:
// see leaves() of land.icn.  Near the eye it is not drawn, since there is one
// with all its leaves.

vec3 shape(vec3 p)
{
   float up = texcoord.y < -8.0 ? texcoord.x : p.y;
   if (texcoord.y < -12.0) {
      float m = -16.0 - texcoord.y;
      vec2 foot = vec2(floor(m / 2048.0), mod(m, 2048.0)) * 2.0 - 1999.0;
      if (distance(foot, leafy.xy) < leafy.z) return vec3(foot.x, 0.0, foot.y);
   }
   up = amount > 18.5 && amount < 20.0 ? up * up * 14.0 : 0.25 * up;
   vec2 at = scene.xz;
   float gust = 0.6 + 0.4 * sin(time * 0.7 + at.x * 0.25);
   p.x += up * gust * (0.045 * sin(time * 1.9 + at.x * 1.3 + at.y * 0.7) +
                       0.015 * sin(time * 5.1 + p.z * 6.0 + p.y * 3.0));
   p.z += up * gust * 0.030 * sin(time * 1.5 + at.y * 1.1);
   return p;
}

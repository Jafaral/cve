// surface.glsl - how a point of CVE's world looks.
//
// The renderer of Unicon gives the color of a point under three spots of
// red, green and blue, one at each of the lamps nearest to the eye.  They
// serve only to tell which of these lamps the point is in the shadow of.
// The light itself is worked out here, for all the lamps of the room.
// See src/client/looks.icn, which sets the uniforms.

uniform vec3 lo, hi;           // the corners of the room
uniform vec3 eye;              // where the eye is
uniform vec4 grid;             // the first lamp (x, z), and from one to the next
uniform vec2 count, halfs;     // lamps each way; half the sides of one
uniform vec3 key0, key1, key2; // the lamps that cast shadows
uniform vec3 keyw;             // and how much of a shadow each casts; outdoors
                               // y is how far from the eye there are any
uniform vec3 win1, win2, win3; // the middles of up to three windows
uniform vec4 way1, way2, way3; // the ways they face, and their areas
uniform vec2 pane1, pane2, pane3; // half their sizes, if the sun can reach them
uniform vec2 row1, row2, row3; // from each window of a row to the next; how many
uniform vec4 plan1, plan2, plan3; // floors around the eye that are mirrors
uniform vec2 storey;           // their height, and whether there are any
uniform float outdoors, power, trim, mirror;
// how far each place of the land is from the edge of a street, and of a path;
// where these two pictures are, x and z, and how large
uniform sampler2D streets, paths;
uniform vec4 chart;
uniform vec4 leafy;            // around x, z, so far, trees have all their leaves

const vec3 LAMP = vec3(1.0, 0.955, 0.89);

float hash(vec2 p) {
   p = fract(p * vec2(123.34, 456.21));
   p += dot(p, p + 45.32);
   return fract(p.x * p.y);
}
float vnoise(vec2 p) {
   vec2 i = floor(p), f = fract(p);
   f = f * f * (3.0 - 2.0 * f);
   return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
              mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
   return 0.5 * vnoise(p) + 0.25 * vnoise(p * 2.03 + 7.1) +
          0.125 * vnoise(p * 4.1 + 3.7) + 0.125 * vnoise(p * 8.3 + 1.3);
}
// how much of a detail that is so large, in meters, can be seen from here
float seen(float len) {
   return clamp(len / (depth * 0.0016 + 1e-5) - 0.6, 0.0, 1.0);
}

// how much a shadow lets through of lamp k, whose light is one of the
// channels of the color that the renderer gives
float dim;                     // what the renderer gives without any spot

float through(float got, float own, vec3 key, vec3 P, vec3 N, float much) {
   if (much <= 0.0 || own < 0.02) return 1.0;
   vec3 v = key - P;
   vec3 l = normalize(v);
   float nl = dot(N, l);
   float cone = smoothstep(0.4384, 0.5333, l.y);
   float vis = clamp((got / own - dim) / 0.714 / max(nl, 0.02), 0.0, 1.0);
   vis = clamp(vis + 1.0 - cone, 0.0, 1.0);
   return mix(1.0, vis, much * smoothstep(0.03, 0.14, nl));
}

vec3 daylight(vec3 P, vec3 N, vec3 at, vec4 way, vec2 row) {
   if (way.w <= 0.0) return vec3(0);
   vec3 along = vec3(way.z, 0.0, -way.x) * row.x;
   float sum = 0.0;
   for (float i = 0.0; i < row.y; i++) {
      vec3 v = at + along * (i - 0.5 * (row.y - 1.0)) - P;
      float d2 = dot(v, v);
      vec3 l = v / sqrt(d2 + 1e-4);
      float nl = max(dot(N, l) * 0.8 + 0.2, 0.0);
      float wl = max(dot(way.xyz, -l) * 0.9 + 0.1, 0.0);
      sum += 0.9 * way.w * nl * wl / (d2 + 0.5 * way.w + 0.3);
   }
   return skylight() * sum;
}

// the sun through a window, on what it falls on
float sunbeam(vec3 P, vec3 N, vec3 at, vec4 way, vec2 pane, vec2 row) {
   vec3 sun = normalize(sunat.xyz);
   float in_ = -dot(way.xyz, sun), nl = dot(N, sun);
   if (pane.x <= 0.0 || in_ < 0.04 || nl < 0.02) return 0.0;
   float t = -dot(at - P, way.xyz) / in_;
   if (t < 0.02) return 0.0;
   vec3 d = P + sun * t - at;
   vec2 q = vec2(dot(d, vec3(way.z, 0.0, -way.x)), d.y);
   if (row.y > 1.0) {          // the nearest window of the row
      float odd = 0.5 * (row.y - 1.0);
      q.x -= row.x * (clamp(floor(q.x / row.x + odd + 0.5), 0.0, row.y - 1.0) - odd);
   }
   float soft = 0.012 + 0.011 * t;
   vec2 e = smoothstep(vec2(-soft), vec2(soft), pane - abs(q));
   // the bars of the frame
   vec2 bar = abs(q - vec2(0.0, 0.25 * pane.y));
   e *= smoothstep(0.022 - soft, 0.030 + soft, bar) * 0.94 + 0.06;
   return e.x * e.y * nl * smoothstep(0.04, 0.2, in_);
}

// the street lamps are lit when the sun is down
float dusk() { return 1.0 - smoothstep(-0.02, 0.20, sunat.y); }

vec3 streetlamp(vec3 P, vec3 N, vec3 at, bool both) {
   vec3 v = at - P;
   float d2 = dot(v, v), nl = dot(N, v / sqrt(d2 + 1e-4));
   nl = both ? 0.5 + 0.5 * abs(nl) : max(nl, 0.0);
   return at.y == 0.0 ? vec3(0) : vec3(1.0, 0.78, 0.48) * 9.0 * nl / (d2 + 1.5);
}

// a lamp at v, seen in what is wet
float glint(vec3 R, vec3 v) {
   return pow(max(dot(R, normalize(v)), 0.0), 90.0);
}

vec3 film(vec3 c) {            // bright things turn white by and by
   c = c * (2.51 * c + 0.03) / (c * (2.43 * c + 0.59) + 0.14);
   return pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
}

// how far p is outside of a street and of a path, up to 3 meters
float street, trail;

void tracks(vec2 p) {
   vec2 at = (p - chart.xy) / chart.zw;
   street = trail = 3.0;
   if (chart.z == 0.0 || min(at.x, at.y) < 0.001 || max(at.x, at.y) > 0.999) return;
   at.y = 1.0 - at.y;
   street = (texture(streets, at).r * 255.0 - 128.0) / 42.0;
   trail = (texture(paths, at).r * 255.0 - 128.0) / 42.0;
}

// small grains, with no pattern far from 0, 0
float grit(vec2 p) {
   p = mod(p, 2.0) * 64.0;
   return 0.6 * vnoise(p) + 0.4 * vnoise(mat2(0.8, 0.6, -0.6, 0.8) * p * 1.7);
}

// the ground outdoors: grass, asphalt or concrete
vec3 ground(vec2 p, float d) {
   tracks(p);
   float px = 0.0016 * d + 0.004;          // about a pixel, in meters
   float big = fbm(p * 0.045), mid = fbm(p * 0.6);
   vec3 c = mix(vec3(0.085, 0.145, 0.030), vec3(0.175, 0.215, 0.055), big);
   c *= 0.72 + 0.56 * mid;
   c *= mix(1.0, 0.55 + 0.9 * grit(p * 0.31), seen(0.05));
   c *= mix(1.0, 0.5 + grit(p), seen(0.012));
   // fields on the hills
   float far = smoothstep(560.0, 700.0, length(p - vec2(-60.0, 90.0)));
   vec2 q = p * 0.008 + 0.7 * vec2(fbm(p * 0.006), fbm(p * 0.006 + 4.0));
   float field = hash(floor(q)), rows = 0.5 + 0.5 * sin(dot(p, vec2(0.8, 0.6)) * 2.2);
   vec3 crop = field < 0.4 ? vec3(0.36, 0.29, 0.10) : field < 0.7 ?
               vec3(0.13, 0.19, 0.045) : vec3(0.25, 0.24, 0.075);
   c = mix(c, crop * (0.85 + 0.3 * mid) * mix(1.0, 0.9 + 0.2 * rows, seen(1.4)), far);
   // worn earth along the edges
   c = mix(c, vec3(0.20, 0.15, 0.09) * (0.7 + 0.6 * mid),
           0.5 * (1.0 - smoothstep(0.0, 0.18 + 0.25 * mid, trail)));

   float path = 1.0 - smoothstep(-px, px, trail);
   vec3 stone = vec3(0.50, 0.47, 0.42) * (0.80 + 0.28 * fbm(p * 1.9)) *
                mix(1.0, 0.82 + 0.36 * grit(p + 3.0), seen(0.012));
   vec2 slabs = abs(fract(p / 1.6) - 0.5);
   float slab = max(slabs.x, slabs.y);
   stone *= 1.0 - 0.45 * smoothstep(0.493, 0.497, slab) * seen(0.02);
   c = mix(c, stone, path);

   float curb = 1.0 - smoothstep(-px, px, street - 0.16);
   c = mix(c, vec3(0.40, 0.385, 0.36) * (0.85 + 0.3 * mid), curb);
   float road = 1.0 - smoothstep(-px, px, street);
   vec3 tar = vec3(0.060, 0.060, 0.064) * (0.80 + 0.45 * fbm(p * 0.7)) *
              mix(1.0, 0.65 + 0.7 * grit(p), seen(0.014));
   // it was mended here and there
   tar *= 1.0 - 0.22 * smoothstep(0.60, 0.62, vnoise(p * vec2(0.13, 0.31) + 5.0));
   return mix(c, tar, road);
}

// drops that fall into water: which way the rings of the nearest make it lean
vec2 rings(vec2 p) {
   vec2 sum = vec2(0);
   for (int k = 0; k < 2; k++) {
      vec2 q = p * (3.1 + 1.7 * float(k)) + 5.3 * float(k), id = floor(q);
      float h = hash(id + float(k)), t = time * 1.1 + h * 7.0;
      vec2 at = q - id - 0.5 - 0.5 * (vec2(hash(id + floor(t)), hash(id.yx + floor(t) + 3.0)) - 0.5);
      float r = length(at), big = 0.45 * fract(t);
      float wave = sin((r - big) * 60.0) * exp(-abs(r - big) * 26.0) * (1.0 - fract(t));
      sum += wave * at / (r + 0.01);
   }
   return sum;
}

// far things take the color of the air
vec3 haze(vec3 c, vec3 way, float d) {
   vec3 flat_ = normalize(vec3(way.x, 0.02, way.z));
   float far = 900.0 / (1.0 + 2.2 * wet() + 4.0 * smoothstep(0.0, 0.3, white()));
   return mix(c, skycolor(flat_, time), 1.0 - exp(-pow(d / far, 1.4)));
}

bool over(vec3 at, vec4 p) {
   return at.x > p.x && at.z > p.y && at.x < p.z && at.z < p.w;
}

vec4 surface(vec4 color)
{
   int kind = int(amount + 0.5);
   if (kind == 30) kind = 11;  // the wood of a tree
   if (kind == 23)             // the words of the tour
      return vec4(albedo.rgb, 1.0);
   vec3 P = scene, N = scenenormal, E = eye;
   // what is drawn under the floor is the picture in it
   bool image = mirror > 0.5 && P.y < lo.y - 0.004;
   if (image) {
      P.y = 2.0 * lo.y - P.y;
      N.y = -N.y;
      E.y = 2.0 * lo.y - E.y;
   }
   else if (storey.y > 0.5 && kind != 1 && kind != 15 &&
            P.y < storey.x + 0.004) {
      // a floor that is a mirror hides the storey under it
      vec3 at = mix(eye, P, (eye.y - storey.x) / (eye.y - P.y));
      if (over(at, plan1) || over(at, plan2) || over(at, plan3)) discard;
   }
   vec3 V = normalize(E - P);
   if (abs(amount - 19.0) < 0.1 && chart.z > 0.0) {   // blades grow around the eye, on grass
      float d = distance(E, P);
      if (hash(floor(point.zx * 90.0) + 2.0) < 1.6 * white()) discard;   // or snow is on them
      if (hash(floor(point.xz * 90.0)) < smoothstep(3.5, 6.5, d)) discard;
      tracks(P.xz);
      if (min(trail, street - 0.16) < 0.03) discard;
   }
   if (kind == 17)             // the sky all around
      return vec4(film(skycolor(-V, time) * 0.92), 1.0);
   bool back = dot(N, V) < 0.0;
   if ((kind == 3 || kind == 22) && abs(dot(N, V)) < 0.004) discard;   // seen edge on
   vec3 shown = N;             // the side that the renderer lit
   if (back) {
      // the wall of the next room may be in the very same place
      if (kind == 1 || kind == 2 || kind == 3 || kind == 12 || kind == 15 ||
          kind == 22 || kind == 24 || kind == 25 || kind == 26 || (kind == 10 && outdoors > 0.5)) discard;
      N = -N;
   }

   dim = kind == 16 || kind == 31 ? 0.2 : 0.007;
   vec3 base = pow(max(albedo.rgb, 0.0), vec3(2.2));
   if (kind == 16) base *= 0.55;
   float rough = 0.45, F0 = 0.04, metal = 0.0, gloss = 1.0;
   vec3 bump = vec3(0), glow = vec3(0);

   if (kind == 5) {            // a lamp: a panel in a thin frame
      vec2 at = P.xz - grid.xy;
      at -= grid.zw * clamp(floor(at / grid.zw + 0.5), vec2(0), count - 1.0);
      vec2 e = halfs - abs(at);
      if (abs(P.y - hi.y) < 0.05) {
         float frame = smoothstep(0.012, 0.016, min(e.x, e.y));
         float prism = 0.96 + 0.04 * sin(at.x * 420.0) * sin(at.y * 420.0) *
                       seen(0.015);
         return vec4(mix(vec3(0.62), vec3(1.0, 0.99, 0.965) * prism, frame), 1.0);
      }
      if (length(texcoord) == 0.0 && base.r > 0.95) base = LAMP;
      return vec4(film(base * 2.4), 1.0);
   }
   if (kind == 20)             // the globe of a street lamp
      return vec4(film(mix(vec3(0.55), vec3(2.6, 2.1, 1.4), dusk()) *
                       (0.55 + 0.45 * abs(dot(N, V)))), 1.0);
   if (kind == 13)             // a slide, a name over a head, or a bubble
      return vec4(base, 1.0);
   if (kind == 14) {           // a screen: some lines of a program
      vec2 q = point.xy * vec2(1.0, -1.0);
      vec2 cell = vec2(q.x + 0.265, q.y + 0.50) / vec2(0.0068, 0.0145);
      float line = floor(cell.y), at = floor(cell.x);
      float from = 2.0 + 3.0 * floor(hash(vec2(line, 3.0)) * 3.0);
      float to = from + 8.0 + 34.0 * hash(vec2(line, 9.0));
      float on = step(from, at) * step(at, to) * step(0.16, hash(vec2(at, line))) *
                 step(0.12, hash(vec2(line, 1.0)));
      vec2 f = fract(cell);
      on *= step(0.22, f.y) * step(f.y, 0.78) * step(f.x, 0.8);
      float word = hash(vec2(floor((at + 3.0 * line) / 6.0), line));
      vec3 ink = word < 0.3 ? vec3(0.45, 0.75, 1.0) : word < 0.5 ?
                 vec3(0.95, 0.65, 0.40) : word < 0.65 ? vec3(0.55, 0.85, 0.5) :
                 vec3(0.85, 0.87, 0.9);
      vec3 c = mix(vec3(0.075, 0.085, 0.115), ink, on * mix(0.45, 1.0, seen(0.007)));
      if (cell.x < 1.0) c = vec3(0.12, 0.13, 0.17);
      return vec4(c * 1.05, 1.0);
   }

   if (kind == 1) {            // vinyl tiles, waxed
      vec2 g = (P.xz - lo.xz) / 0.305;
      vec2 id = floor(g), f = abs(fract(g) - 0.5);
      float joint = smoothstep(0.488, 0.497, max(f.x, f.y)) * seen(0.006);
      float tone = hash(id) - 0.5;
      float grain = vnoise(P.xz * 95.0) * 0.6 + vnoise(P.xz * 210.0) * 0.4;
      float cloud = fbm(P.xz * 7.0 + id * 3.1);
      base *= 0.80 * (1.0 + 0.16 * tone + 0.22 * (cloud - 0.5));
      base *= mix(1.0, 0.78 + 0.44 * smoothstep(0.25, 0.75, grain), 0.7 * seen(0.011));
      base *= 1.0 - 0.45 * joint;
      rough = 0.10 + 0.12 * fbm(P.xz * 1.7);
      F0 = 0.05;
      bump.xz = 0.012 * vec2(vnoise(P.xz * 3.0) - 0.5, vnoise(P.xz * 3.0 + 9.0) - 0.5);
      gloss = 1.0 - joint;
   }
   else if (kind == 15 || kind == 7) {   // wood: floor boards, or furniture
      vec2 q = kind == 15 ? P.xz : point.xz + point.yy * vec2(0.3, 1.0);
      float lane = 0.0;
      if (kind == 15) {
         lane = floor(q.y / 0.085);
         q.x += 1.7 * hash(vec2(lane, 2.0));
         float end = floor(q.x / 1.4);
         lane += 17.0 * end;
         base *= 0.82 + 0.36 * hash(vec2(lane, 5.0));
         float j = abs(fract(q.y / 0.085) - 0.5);
         base *= 1.0 - 0.5 * smoothstep(0.47, 0.495, j) * seen(0.005);
      }
      float warp = fbm(vec2(q.x * 0.9, q.y * 5.0) + lane);
      float ring = 0.5 + 0.5 * sin((q.y * 34.0 + warp * 9.0) * 2.2);
      float pore = vnoise(vec2(q.x * 9.0, q.y * 330.0));
      base *= 0.74 + 0.30 * ring * (0.5 + 0.5 * warp) + 0.12 * warp;
      base *= mix(1.0, 0.86 + 0.28 * pore, seen(0.004));
      rough = kind == 15 ? 0.16 : 0.28;
      F0 = 0.045;
   }
   else if (kind == 12 || kind == 21) {  // carpet, on a floor or on steps
      if (kind == 21) P.xz += P.yy;
      float a = vnoise(P.xz * 230.0), b = vnoise(P.xz * 90.0 + 5.0);
      float s = seen(0.006);
      base *= mix(1.0, 0.55 + 0.9 * a, 0.75 * s) * (0.9 + 0.2 * b);
      base *= 0.93 + 0.14 * fbm(P.xz * 1.3);
      bump.xz = 0.45 * s * vec2(a - 0.5, b - 0.5);
      rough = 1.0; F0 = 0.0;
      if (kind == 21) P.xz -= P.yy;
   }
   else if (kind == 2) {       // tiles of a hung ceiling, in white rails
      vec2 g = fract((P.xz - lo.xz) / 0.6);
      vec2 f = 0.6 * (0.5 - abs(g - 0.5));
      float rail = 1.0 - smoothstep(0.010, 0.013, min(f.x, f.y));
      base = mix(vec3(dot(base, vec3(0.33))), base, 0.35);
      base = mix(base, vec3(0.80), 0.62);
      float pit = vnoise(P.xz * 130.0) * vnoise(P.xz * 61.0 + 3.0);
      base *= 1.0 - 0.55 * smoothstep(0.42, 0.62, pit) * seen(0.008) * (1.0 - rail);
      base *= 1.0 - 0.35 * (1.0 - smoothstep(0.013, 0.020, min(f.x, f.y)) - rail);
      base = mix(base, vec3(0.78), rail);
      rough = mix(1.0, 0.35, rail);
      F0 = 0.02;
   }
   else if (kind == 3) {       // painted plaster, with a skirting board
      vec2 q = abs(N.x) > 0.5 ? P.zy : P.xy;
      float s = seen(0.012);
      float a = vnoise(q * 85.0), b = vnoise(q * 85.0 + vec2(0.35, 0.0) + 0.0);
      float c = vnoise(q * 85.0 + vec2(0.0, 0.35));
      vec3 side = abs(N.x) > 0.5 ? vec3(0, 0, 1) : vec3(1, 0, 0);
      bump = 0.22 * s * ((a - b) * side + (a - c) * vec3(0, 1, 0));
      base *= 0.97 + 0.06 * fbm(q * 1.1);
      float up = P.y - lo.y;
      if (trim > 0.5 && up < 0.105) {
         float top = 1.0 - smoothstep(0.098, 0.105, up);
         base = mix(base, vec3(0.030, 0.028, 0.028), top);
         bump = mix(bump, vec3(0, 0.6 * smoothstep(0.088, 0.103, up), 0), top);
         rough = 0.3;
      }
      else rough = 0.62;
   }
   else if (kind == 22) {      // a wall of bricks
      vec2 q = (abs(N.x) > 0.5 ? P.zy : P.xy) / vec2(0.225, 0.075);
      float line = floor(q.y);
      q.x += 0.5 * mod(line, 2.0);
      vec2 id = vec2(floor(q.x), line);
      vec2 f = (0.5 - abs(fract(q) - 0.5)) * vec2(0.225, 0.075);
      float joint = (1.0 - smoothstep(0.004, 0.007, min(f.x, f.y))) * seen(0.010);
      float grain = vnoise(q * vec2(38.0, 13.0));
      base *= 0.66 + 0.62 * hash(id) * hash(id.yx + 4.0) + 0.24 * hash(id + 9.0);
      base *= mix(1.0, 0.75 + 0.5 * grain, seen(0.006));
      base *= 0.86 + 0.28 * fbm(q * 0.13);
      base = mix(base, vec3(0.36, 0.34, 0.31), joint * 0.85);
      // stone above and below
      float up = P.y - lo.y, down = hi.y - P.y;
      if (up < 0.35 || down < 0.22)
         base = vec3(0.42, 0.40, 0.36) * (0.8 + 0.4 * fbm(q * 0.6));
      rough = 0.85; F0 = 0.02;
      bump = -0.4 * joint * vec3(0, sign(fract(q.y) - 0.5), 0);
   }
   else if (kind == 9) {       // woven cloth
      vec2 w = point.xz * 420.0 + point.yy * vec2(0.0, 420.0);
      float t = 0.5 + 0.25 * (sin(w.x) + sin(w.y));
      base *= mix(1.0, 0.55 + 0.9 * t, 0.6 * seen(0.012));
      rough = 1.0; F0 = 0.0;
      glow += base * 0.10 * pow(1.0 - max(dot(N, V), 0.0), 3.0);
   }
   else if (kind == 8) { metal = 1.0; rough = 0.24; }
   else if (kind == 0 || kind == 16) { rough = 0.36; }
   else if (kind == 31) {      // people; see src/tools/people.icn for the picture
      vec2 q = vec2(texcoord.x, 1.0 - texcoord.y) * 1024.0;   // from the top
      float edge = 1.0 - max(dot(N, V), 0.0);
      if (texcoord.x >= 1.0) { // hair: strands, and little that shines
         base *= 0.75 + 0.5 * vnoise(vec2(q.x * 0.9, q.y * 0.06));
         rough = 0.62; F0 = 0.03; gloss = 0.35;
      }
      else if (q.x < (q.y < 704.0 ? 384.0 : 320.0)) {      // skin
         float s = seen(0.004);
         float a = vnoise(q * 1.9), b = vnoise(q * 0.35), c = vnoise(q * 0.9 + 5.0);
         base *= mix(1.0, 0.94 + 0.12 * a, s);
         base *= mix(vec3(1), vec3(1.03, 0.97, 0.96), b);
         bump = 0.20 * s * (vec3(a, c, vnoise(q * 1.9 + 11.0)) - 0.5);
         rough = 0.60; F0 = 0.026; gloss = 0.35 + 0.5 * c;
      }
      else if (q.y > 704.0 && q.x < 576.0) { rough = 0.5; gloss = 0.7; }   // shoes
      else if (q.y > 704.0) { rough = 0.12; F0 = 0.03; }    // eyes
      else {                   // cloth: threads, and no shine at all
         float s = seen(0.0025);
         base *= mix(1.0, 0.80 + 0.25 * vnoise(q * vec2(2.3, 0.6)) + 0.15 * vnoise(q * vec2(0.6, 2.3) + 7.0), s);
         base *= 0.90 + 0.20 * vnoise(q * 0.11);
         rough = 1.0; F0 = 0.0; gloss = 0.0;
         glow += base * 0.04 * edge * edge * edge;
      }
   }
   else if (kind == 4) { rough = 0.30; }
   else if (kind == 11) { rough = 0.9; F0 = 0.02; }
   else if (kind == 18 || kind == 19) {  // leaves and blades of grass
      vec3 id = floor(point * vec3(7.0, 5.0, 7.0));
      float tone = hash(id.xz + id.y);
      base *= 0.32 + 0.46 * tone;
      base = mix(base, base * vec3(1.7, 1.25, 0.45), 0.6 * hash(id.zx + 3.0));
      rough = 0.7; F0 = 0.02;
   }

   else if (kind == 24) {      // the ground
      float d = distance(E, P);
      base = ground(P.xz, d);
      rough = 0.95; F0 = 0.02;
      float s = seen(0.05) * smoothstep(0.0, 0.05, min(trail, street));
      bump.xz = 0.5 * s * vec2(vnoise(P.xz * 21.0) - 0.5, vnoise(P.xz * 21.0 + 9.0) - 0.5);
   }
   else if (kind == 26) {      // patterned panels: triangles, blue and yellow
      vec2 q = vec2(texcoord.x, texcoord.y * 2.0);
      float up = fract(q.y), at = abs(fract(q.x + 0.5 * floor(q.y)) - 0.5) * 2.0;
      base = mix(vec3(0.40, 0.31, 0.07), vec3(0.13, 0.20, 0.30),
                 mix(0.5, step(at, up), seen(0.3)));
      float e = 0.5 - abs(fract(texcoord.x) - 0.5);
      base = mix(base, vec3(0.5), (1.0 - smoothstep(0.02, 0.05, min(e, 0.5 - abs(up - 0.5)))) * seen(0.06));
      rough = 0.4;
   }
   else if (kind == 27) {      // shingles
      vec2 q = vec2(abs(N.x) > abs(N.z) ? P.z : P.x, P.y * 2.2) / vec2(0.30, 0.42);
      q.x += 0.5 * mod(floor(q.y), 2.0);
      base *= 0.72 + 0.5 * mix(0.5, hash(floor(q)), seen(0.3));
      base *= 1.0 - 0.4 * smoothstep(0.80, 0.98, fract(q.y)) * seen(0.12);
      rough = 0.9; F0 = 0.02;
   }
   else if (kind == 29) {      // paint on the street
      base *= 0.55 + 0.45 * smoothstep(0.30, 0.55, vnoise(P.xz * 9.0));
      rough = 0.7;
   }
   else if (kind == 28) {      // the needles of a fir
      base *= 0.22 + 0.42 * mix(0.5, vnoise(P.xy * 7.0 + P.zz * 5.0), seen(0.2));
      base *= mix(1.0, 0.45 + 1.1 * vnoise(vec2(P.x + P.z, P.y) * 42.0), seen(0.05));
      rough = 0.9; F0 = 0.02;
   }

   vec3 flatN = N;
   float water = 0.0;
   if (outdoors > 0.5 && lo.y < -500.0) {     // under the open sky
      float W = wet(), S = white();
      bool leaf = kind == 18 || kind == 19 || kind == 28;
      if (kind == 16 || kind == 31) W = S = 0.0;
      float hard = kind == 24 ? 1.0 - smoothstep(-0.03, 0.03, min(trail, street - 0.16)) :
                   kind == 29 ? 1.0 : 0.0;
      float top = smoothstep(0.55, 0.92, N.y);
      if (W > 0.0) {
         base *= mix(1.0, leaf ? 0.85 : hard > 0.0 ? 0.50 : 0.72, W * (kind == 25 ? 0.0 : 1.0));
         // it stands in the low places of a street, and runs over the rest
         float low = smoothstep(0.50, 0.62, fbm(P.xz * 0.35 + 3.0) + 0.10 * (W - 1.0));
         water = W * hard * top * mix(0.35, 1.0, low);
         bump = mix(bump, vec3(0), water);
         if (low > 0.0 && water > 0.0)
            bump.xz += 0.22 * W * low * seen(0.03) * rings(P.xz);
         rough = mix(rough, leaf ? rough : 0.35, 0.8 * W * (1.0 - water));
         rough = mix(rough, 0.03, water);
      }
      if (S > 0.0) {
         float n = fbm(P.xz * 1.3 + P.y);
         float lies = leaf ? 0.80 * smoothstep(-0.35, 0.55, N.y + 0.5 * (n - 0.5)) :
                             smoothstep(0.42, 0.72, N.y + 0.30 * (n - 0.5));
         if (kind == 24 || kind == 29) {
            // cars and feet have been there
            float worn = kind == 29 ? 1.0 : 1.0 - smoothstep(-0.9, 0.1, street);
            float feet = (1.0 - smoothstep(-0.7, 0.0, trail)) * (1.0 - worn);
            lies *= 1.0 - 0.75 * worn * smoothstep(0.25, 0.60, fbm(P.xz * vec2(0.9, 0.7) + 8.0) + 0.12)
                        - 0.45 * feet * smoothstep(0.35, 0.6, fbm(P.xz * 2.3));
         }
         // it grows in spots, until all is covered
         lies *= smoothstep(0.0, 0.35, S * 1.35 - n * 0.9);
         vec3 snow = vec3(0.80, 0.84, 0.90) * (0.90 + 0.16 * fbm(P.xz * 0.8));
         base = mix(base, snow, lies);
         rough = mix(rough, 0.8, lies);
         bump = mix(bump, vec3(0.10 * (vnoise(P.xz * 3.0) - 0.5), 0, 0.10 * (vnoise(P.zx * 3.0 + 7.0) - 0.5)), lies);
      }
   }
   N = normalize(N + bump);
   float NV = max(dot(N, V), 0.02);

   // corners and edges of a room get less light
   vec3 a = max(P - lo, 0.0), b = max(hi - P, 0.0), w = step(abs(flatN), vec3(0.7));
   vec3 near = exp(-3.6 * a) + exp(-3.6 * b);
   float ao = 1.0;
   if (outdoors < 0.5)
      ao = (1.0 - 0.42 * w.x * near.x) * (1.0 - 0.42 * w.y * near.y) *
           (1.0 - 0.42 * w.z * near.z);

   vec3 light = vec3(0), shine = vec3(0);
   vec3 R = reflect(-V, N);

   if (outdoors > 0.5) {
      vec3 SUN = normalize(sunat.xyz);
      bool plant = kind == 18 || kind == 19 || kind == 28;
      float nl = dot(N, SUN), own = max(dot(shown, SUN), 0.0);
      nl = plant ? 0.35 + 0.65 * abs(nl) : max(nl, 0.0);
      float vis = 1.0;
      if (keyw.x > 0.0 && !back && own > 0.03 && albedo.r > 0.02)
         vis = clamp((color.r / albedo.r - dim) / min(own, 0.78), 0.0, 1.0);
      // the shadows end by and by
      if (keyw.y > 0.0) vis = mix(vis, 1.0, smoothstep(0.65, 0.92, distance(E, P) / keyw.y));
      vec3 around = mix(vec3(0.20, 0.18, 0.16), vec3(0.22, 0.29, 0.42),
                        0.5 + 0.5 * N.y);
      // clouds light everything evenly
      around = mix(around, vec3(0.44, 0.45, 0.47) * (0.72 + 0.28 * N.y), cover());
      light = sunlight() * 1.30 * nl * vis +
              around * mix(vec3(0.13, 0.15, 0.24), skylight() * 1.15, day()) +
              sunlight() * vec3(0.17, 0.15, 0.13) * (0.8 - 0.2 * N.y);  // sent on by what it shines on
      float on = dusk();
      if (on > 0.0)
         light += on * (streetlamp(P, N, key0, plant) + streetlamp(P, N, key1, plant) +
                        streetlamp(P, N, key2, plant));
      if (kind == 25) {        // glass, in frames
         vec2 f = fract(texcoord);
         vec2 id = vec2(mod(floor(texcoord.x), 61.0), floor(texcoord.x / 61.0));
         bool car = length(texcoord) == 0.0;
         vec3 sky = skycolor(vec3(R.x, abs(R.y) + 0.02, R.z), time);
         // lower down it shows the trees and houses across from it
         sky = mix(vec3(0.05, 0.065, 0.04) * (0.2 + light), sky,
                   smoothstep(-0.02, 0.22, R.y + 0.10 * (vnoise(R.xz * 9.0 + P.y) - 0.5)));
         float up = 1.0 - f.y, how = hash(id), down = how < 0.55 ? 0.25 + 0.75 * hash(id + 7.0) : 0.0;
         float blind = car ? 0.0 : step(up, down);
         float slat = mix(0.85, 0.7 + 0.3 * sin(P.y * 150.0), seen(0.05));
         vec3 in_ = mix(vec3(0.030, 0.036, 0.042), vec3(0.50, 0.48, 0.42) * slat * 0.55, blind) * light;
         // some rooms have their lamps on when it is dark
         float lit = car ? 0.0 : step(hash(id + 31.0), 0.38) * on;
         in_ += lit * LAMP * mix(vec3(0.62, 0.52, 0.38), vec3(0.42, 0.33, 0.21) * slat, blind);
         float fres = 0.07 + 0.90 * pow(1.0 - NV, 4.0);
         vec3 c = in_ + sky * fres * (0.55 + 0.45 * vis) +
                  2.0 * sunlight() * vis * pow(max(dot(R, SUN), 0.0), 600.0);
         vec2 e = vec2(0.5 - abs(f.x - 0.5), min(f.y, 1.0 - f.y) * 0.5);
         float frame = car ? 0.0 : (1.0 - smoothstep(0.030, 0.042, min(e.x, e.y)));
         frame = max(frame, car ? 0.0 : 1.0 - smoothstep(0.010, 0.016, abs(f.y - 0.32)));
         c = mix(c, vec3(0.52, 0.51, 0.48) * light, frame);
         return vec4(film(haze(c, -V, distance(E, P)) * 0.92), 1.0);
      }
      if (kind == 19) light *= 0.45 + 0.9 * clamp((texcoord.y < -8.0 ? texcoord.x : point.y) * 6.0, 0.0, 1.0);
      if (kind == 10) {        // the buildings are photographs of a sunny day
         vec3 q = albedo.rgb;
         // the sky in them is the sky of the hour
         float hue = q.b / max(q.r, 0.02);
         float blue = max(smoothstep(1.45, 1.8, hue) * smoothstep(0.42, 0.58, q.b),
                          smoothstep(1.05, 1.20, hue) * smoothstep(0.76, 0.86, q.b)) *
                      smoothstep(2.4, 3.4, P.y - lo.y);
         blue = max(blue, smoothstep(0.76, 0.88, min(q.r, min(q.g, q.b))) *
                    smoothstep(6.3, 6.9, P.y - lo.y));
         if (hi.y - P.y < 0.07) discard;
         vec3 lit = sunlight() * 0.62 +
                    mix(vec3(0.030, 0.038, 0.070), 0.42 * skylight(), day());
         vec3 c = base * lit * 1.55 + base * on * 1.5 *
                  (streetlamp(P, N, key0, true) + streetlamp(P, N, key1, true) +
                   streetlamp(P, N, key2, true));
         vec4 day0 = vec4(albedo.rgb, 1.0);
         vec3 mixed = mix(film(c * 0.92), day0.rgb, smoothstep(0.45, 0.75, sunat.y));
         vec3 sky = film(skycolor(normalize(P - eye), time) * 0.92);
         return vec4(mix(mixed, sky, blue), 1.0);
      }
      shine = skylight() * 0.4 +
              6.0 * sunlight() * vis * pow(max(dot(R, SUN), 0.0), 2.0 / (rough * rough + 0.01));
      if (water > 0.0) {       // the sky in it, and the lamps
         vec3 up = vec3(R.x, abs(R.y) + 0.03, R.z);
         shine = mix(shine, skycolor(up, time) * smoothstep(-0.05, 0.25, R.y), water);
         if (on > 0.0) {
            shine += water * on * 6.0 * vec3(1.0, 0.78, 0.48) *
                     (glint(R, key0 - P) + glint(R, key1 - P) + glint(R, key2 - P));
         }
      }
   }
   else {
      vec3 vis = vec3(1);
      if (!back && !image) {
         vis.x = through(color.r, albedo.r, key0, P, shown, keyw.x);
         vis.y = through(color.g, albedo.g, key1, P, shown, keyw.y);
         vis.z = through(color.b, albedo.b, key2, P, shown, keyw.z);
      }
      float sum = 0.0, y = hi.y - 0.03;
      // the top of a wall gets light from the ceiling too
      vec3 Q = abs(N.y) < 0.5 ? vec3(P.x, min(P.y, y - 0.35), P.z) : P;
      int nx = int(count.x), nz = int(count.y);
      for (int i = 0; i < nx; i++)
         for (int j = 0; j < nz; j++) {
            vec3 L = vec3(grid.x + grid.z * float(i), y, grid.y + grid.w * float(j));
            vec3 v = L - Q;
            float d2 = dot(v, v);
            if (d2 > 150.0) continue;
            vec3 l = v / sqrt(d2 + 1e-4);
            float nl = max(dot(N, l) * 0.88 + 0.12, 0.0);
            float ll = max(l.y, 0.0) * 0.86 + 0.14;
            float e = nl * ll / (d2 + 0.55) * (1.0 - smoothstep(80.0, 150.0, d2));
            if (distance(L.xz, key0.xz) < 0.1) e *= vis.x;
            else if (distance(L.xz, key1.xz) < 0.1) e *= vis.y;
            else if (distance(L.xz, key2.xz) < 0.1) e *= vis.z;
            sum += e;
         }
      light = LAMP * sum * 7.4 * power;
      // where a lamp near by is hidden, less comes from around it too
      float hid = dot(1.0 - vis, vec3(1)) / max(dot(keyw, vec3(1)), 1.0);
      ao *= 1.0 - 0.55 * hid;
      light += daylight(P, N, win1, way1, row1) + daylight(P, N, win2, way2, row2) +
               daylight(P, N, win3, way3, row3);
      light += sunlight() * 2.4 *
               (sunbeam(P, N, win1, way1, pane1, row1) + sunbeam(P, N, win2, way2, pane2, row2) +
                sunbeam(P, N, win3, way3, pane3, row3));
      // light that the walls, the floor and the ceiling send on
      light += LAMP * (0.15 + 0.36 * max(-N.y, 0.0)) * mix(ao, 1.0, 0.25);
      light *= mix(1.0, ao, 0.55);

      // the lamps, seen in what is smooth
      if (rough < 0.7 && R.y > 0.02) {
         float t = (y - P.y) / R.y;
         vec2 q = P.xz + R.xz * t - grid.xy;
         vec2 n = clamp(floor(q / grid.zw + 0.5), vec2(0), count - 1.0);
         vec2 d = max(abs(q - n * grid.zw) - halfs, 0.0);
         float soft = 0.02 + rough * rough * t * 1.6;
         float s = exp(-dot(d, d) / (soft * soft));
         float inside = step(lo.x, P.x + R.x * t) * step(P.x + R.x * t, hi.x) *
                        step(lo.z, P.z + R.z * t) * step(P.z + R.z * t, hi.z);
         float size = halfs.x * halfs.y;
         shine += LAMP * 5.0 * s * inside * size / (size + soft * soft);
      }
      shine += LAMP * 0.34 * ao;
   }

   float fres = F0 + (1.0 - F0) * pow(1.0 - NV, 5.0) * (1.0 - rough) * (1.0 - rough);
   if (kind == 31) fres *= gloss;
   vec3 refl = mix(vec3(fres), base * 1.1, metal);
   vec3 c = base * light * (1.0 - 0.85 * metal) + shine * refl + glow;

   if (kind == 6) {            // a window: what is bright in it is the day
      float bright = dot(albedo.rgb, vec3(0.3, 0.6, 0.1));
      vec3 day0 = skylight();
      c = mix(c, base * 1.6 * day0 + 0.35 * day0 * smoothstep(0.55, 0.95, bright),
              smoothstep(0.35, 0.65, bright));
   }

   if (outdoors > 0.5) c = haze(c, -V, distance(E, P));

   float alpha = albedo.a;
   if (kind == 1 || kind == 15) {
      if (mirror > 0.5) {      // the room under the floor shows through it
         float m = 0.10 + 0.55 * pow(1.0 - NV, 2.6);
         m *= (1.0 - 0.8 * rough) * gloss;
         c = base * light;
         alpha = 1.0 - m;
      }
      else alpha = 1.0;
   }
   return vec4(film(c * 0.92), alpha);
}

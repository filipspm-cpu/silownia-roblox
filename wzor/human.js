// Ludzie: ciało rzeźbione z pól odległości (SDF) -> siatka -> szkielet z IK.
import * as THREE from 'three';
const { sin, cos, sqrt, max, min, abs, exp, PI } = Math;
const lerp = (a, b, t) => a + (b - a) * t;

/* ================= POZY ================= */
const HX = 0, HY = 1, HZ = 2, HP = 3, HYW = 4, HRL = 5, SP = 6, CP = 7, CYW = 8, HEP = 9, HEY = 10, HA = 11, FT = 17, FPL = 23, FPR = 24, EP = 25, KP = 31, NP = 37;
const set3 = (p, i, v) => { p[i] = v[0]; p[i + 1] = v[1]; p[i + 2] = v[2]; };
export const P = {
  HX, HY, HZ, HP, HYW, HRL, SP, CP, CYW, HEP, HEY, FPL, FPR,
  reset(p) { p.fill(0); p[HY] = .905; P.elbows(p, [.3, -.1, -1]); P.knees(p, [.08, 0, 1]); P.feet(p, [.11, .09, 0], [-.11, .09, -.02]); P.hands(p, [.25, .84, .03], [-.25, .84, .03]); },
  hip(p, x, y, z, pitch) { p[HX] = x; p[HY] = y; p[HZ] = z; p[HP] = pitch; },
  hands(p, l, r) { set3(p, HA, l); set3(p, HA + 3, r); }, hand(p, s, v) { set3(p, s > 0 ? HA : HA + 3, v); },
  feet(p, l, r) { set3(p, FT, l); set3(p, FT + 3, r); }, foot(p, s, v) { set3(p, s > 0 ? FT : FT + 3, v); },
  elbows(p, v) { set3(p, EP, v); set3(p, EP + 3, [-v[0], v[1], v[2]]); }, knees(p, v) { set3(p, KP, v); set3(p, KP + 3, [-v[0], v[1], v[2]]); },
  stand(p, t) { const b = sin(t * 1.6); p[HRL] = .02 * sin(t * .5); p[HX] = .012 * sin(t * .5); p[HY] = .9; p[CP] = .012 * b; p[HEY] = .25 * sin(t * .37); P.hands(p, [.26, .85 + .004 * b, .06], [-.26, .85 + .004 * b, .05]); P.feet(p, [.13, .09, .02], [-.12, .09, -.02]); },
  walk(p, a, A = .3, lift = .09) {
    p[HY] = .885 + .014 * cos(2 * a); p[HP] = .03; p[HYW] = -.1 * sin(a); p[CYW] = .2 * sin(a); p[HRL] = .025 * cos(a); p[HEP] = .02;
    const f = (s, x) => { const q = a + (s > 0 ? 0 : PI), z = A * sin(q), up = max(0, cos(q)); return [[x, .09 + lift * up + max(0, -z - A * .5) * .25, z], -.25 * max(0, sin(q)) * up + .55 * max(0, -sin(q)) * (.4 + .6 * up)]; };
    const [l, lp] = f(1, .085), [r, rp] = f(-1, -.085); P.feet(p, l, r); p[FPL] = lp; p[FPR] = rp;
    const h = s => { const z = -.8 * A * sin(a + (s > 0 ? 0 : PI)); return [s * .25, .86 + abs(z) * .22 + max(0, z) * .15, .04 + z]; }; P.hands(p, h(1), h(-1));
  },
  run(p, a, A, lift) { // nogi na wysokości pasa bieżni (0,21 m)
    P.walk(p, a, A, lift); p[HY] = .885 + .21 + .035 * abs(cos(a)); p[HP] = .1; p[HZ] = 0;
    for (const i of [FT, FT + 3]) { p[i + 1] += .125; const z = p[i + 2]; p[i + 2] = z - .02; if (z < 0) p[i + 1] += -z * .35 * (p[i + 1] > .25 ? 1 : 0); }
    const h = s => { const k = -sin(a + (s > 0 ? 0 : PI)); return [s * (.24 - max(0, k) * .08), 1.33 + k * .12, .19 + k * .26]; }; P.hands(p, h(1), h(-1)); P.elbows(p, [.35, -.6, -1]);
  },
};

/* ================= RZEŹBA (SDF) ================= */
const ARM = .3, sa = sin(ARM), ca = cos(ARM);
const L1 = .285, L2 = .255, T1 = .42, T2 = .41;
// kość: 0 biodra 1 kręgosłup 2 klatka 3 głowa 4-6 ręka L 7-9 ręka P 10-12 noga L 13-15 noga P
const C = (bone, a, b, ra, rb = ra, s = [1, 1, 1], k = .03) => ({ bone, a, b: b || a, ra, rb, s, k, ms: min(...s) });
function evalPrim(q, x, y, z) {
  const [sx, sy, sz] = q.s, a = q.a, b = q.b;
  const px = (x - a[0]) / sx, py = (y - a[1]) / sy, pz = (z - a[2]) / sz, bx = (b[0] - a[0]) / sx, by = (b[1] - a[1]) / sy, bz = (b[2] - a[2]) / sz;
  const bb = bx * bx + by * by + bz * bz; let t = bb ? (px * bx + py * by + pz * bz) / bb : 0; t = t < 0 ? 0 : t > 1 ? 1 : t;
  const dx = px - bx * t, dy = py - by * t, dz = pz - bz * t;
  return (sqrt(dx * dx + dy * dy + dz * dz) - (q.ra + (q.rb - q.ra) * t)) * q.ms;
}
const smin = (a, b, k) => { const h = max(k - abs(a - b), 0) / k; return min(a, b) - h * h * k * .25; };
const field = prims => (x, y, z) => { let d = 9; for (const q of prims) { const e = evalPrim(q, x, y, z); d = q.sub ? -smin(-d, e, q.k) : smin(d, e, q.k); } return d; };

function bodyPrims({ sex, m, f }) {
  const F = sex === 'f', sh = F ? .163 : .186 + m * .012, hipW = F ? .012 : 0, out = [];
  const add = (...a) => out.push(C(...a));
  add(0, [-.07 - hipW, .945, -.005], [.07 + hipW, .945, -.005], .105 + f * .035, undefined, [1, 1, .9]);
  add(1, [-.045, 1.08, 0], [.045, 1.08, 0], (F ? .088 : .1) + f * .05, undefined, [1, 1.1, .84], .05);
  add(2, [-.06, 1.26, 0], [.06, 1.26, 0], (F ? .108 : .125) + m * .014 + f * .02, undefined, [1, 1.05, .8], .05);
  add(2, [-sh * .55, 1.385, -.012], [sh * .55, 1.385, -.012], .078 + m * .008, undefined, [1, 1, .85], .04);
  add(1, [0, 1.05, .035 + f * .055], null, .085 + f * .085, undefined, [1.1, 1, .85], .05);
  add(2, [0, 1.47, -.02], null, .05, undefined, [1, 1, 1], .05); add(3, [0, 1.44, -.015], [0, 1.6, .005], F ? .047 : .056 + m * .008, undefined, [1, 1, 1], .03);
  for (const s of [1, -1]) {
    const o = s > 0 ? 0 : 3, S = [s * sh, 1.405, -.005], E = [S[0] + s * sa * L1, S[1] - ca * L1, S[2]], W = [E[0] + s * sa * L2, E[1] - ca * L2, S[2]], al = (t, z = 0, n = 0) => [S[0] + s * sa * t + s * ca * n, S[1] - ca * t + sa * n, S[2] + z];
    add(2, [s * .03, 1.5, -.02], [s * sh * .92, 1.432, -.013], .037 + m * .012, .036, [1, 1, 1], .05);
    if (F) add(2, [s * .068, 1.285, .075], null, .064, undefined, [1, .95, .85], .04); else add(2, [s * .075, 1.325, .062 + m * .008], null, .075 + m * .008, undefined, [1.05, .8, .6], .035);
    add(2, [s * (.12 + m * .012), 1.3, -.03], [s * .085, 1.13, -.02], .055 + m * .018, .04, [1, 1, 1], .05);
    add(0, [s * .072, .915, -.06], null, (F ? .094 : .086) + f * .02, undefined, [1, 1, .95], .04);
    add(4 + o, al(.01), null, (F ? .047 : .055) + m * .013, undefined, [1, 1.15, 1], .05);
    add(4 + o, S, E, (F ? .041 : .047) + m * .012 + f * .008, F ? .033 : .038, [1, 1, 1], .03);
    add(4 + o, al(.1, .014 + m * .008), al(.19, .012), .034 + m * .012, .028, [1, 1, 1], .02); add(4 + o, al(.08, -.016), al(.2, -.012), .034 + m * .013, .026, [1, 1, 1], .02);
    add(5 + o, E, W, F ? .034 : .038, F ? .021 : .0255, [1, 1, 1], .02); add(5 + o, al(L1 + .03, .004, .006), al(L1 + .12, .003, .004), (F ? .034 : .041) + m * .005, .028, [1, 1, 1], .02);
    const hx = s * (.092 + hipW * .6), kx = s * .1;
    add(10 + o, [hx, .9, 0], [kx, .5, .008], .083 + f * .02 + (F ? .005 : 0) + m * .006, .05 + f * .006, [1, 1, 1], .035);
    add(10 + o, [hx * 1.08, .78, .03], [kx, .58, .022], .05 + m * .012, .036, [1, 1, 1], .03); add(10 + o, [hx, .78, -.035], [kx, .58, -.02], .05 + m * .008, .034, [1, 1, 1], .03);
    add(11 + o, [kx, .5, .012], null, .047 + f * .006, undefined, [1, 1.1, 1], .02); add(11 + o, [kx, .5, 0], [kx, .09, -.012], .047, .0315, [1, 1, 1], .02);
    add(11 + o, [kx * 1.03, .41, -.028], [kx, .25, -.022], .045 + m * .008 + f * .006, .03, [1, 1, 1], .025);
  }
  return { prims: out, sh };
}
const EYE = [.0325, 1.664, .0795];
function headPrims(sex) {
  const F = sex === 'f', out = [], add = (...a) => { const q = C(...a); out.push(q); return q; };
  add(3, [0, 1.692, -.012], null, .1, undefined, [.79, .93, .98], .03); add(3, [0, 1.71, .03], null, .062, undefined, [1.05, .9, .85], .04);
  add(3, [0, 1.64, .035], [0, 1.578, .062], .056, F ? .019 : .024, [1, 1, .95], .03); add(3, [0, 1.562, .073], null, F ? .015 : .02, undefined, [1.25, .9, .9], .025);
  add(3, [0, 1.44, -.015], [0, 1.6, .005], F ? .047 : .058, undefined, [1, 1, 1], .03);
  for (const s of [1, -1]) {
    add(3, [s * .036, 1.634, .06], null, .03, undefined, [1, 1, .9], .025); add(3, [s * (F ? .041 : .049), 1.607, .012], [s * .015, 1.564, .064], F ? .017 : .02, .015, [1, 1, 1], .03);
    add(3, [s * .012, 1.688, .092], [s * .045, 1.688, .078], F ? .008 : .011, .009, [1, 1, 1], .018);
    const e = add(3, [s * EYE[0], EYE[1], .108], null, .014, undefined, [1.25, .9, 1], .016); e.sub = 1;
    add(3, [s * EYE[0], EYE[1], EYE[2]], null, .0148, undefined, [1, 1, 1], .004);
    add(3, [s * .0115, 1.6315, .1], null, .0085, undefined, [1, .85, 1], .01);
    add(3, [s * .076, 1.655, -.008], [s * .08, 1.677, -.014], .017, .021, [.38, 1, .8], .008);
  }
  add(3, [0, 1.674, .096], [0, 1.637, .116], .0065, F ? .0105 : .0125, [1, 1, 1], .014);
  for (const s of [1, -1]) { add(3, [0, 1.6035, .0895], [s * .02, 1.6, .0805], F ? .0062 : .0052, .004, [1, 1, 1], .012); add(3, [0, 1.5925, .0885], [s * .018, 1.5955, .0805], F ? .0072 : .0064, .004, [1, 1, 1], .012); }
  const mo = add(3, [-.023, 1.5982, .098], [.023, 1.5982, .098], .0016, undefined, [1, 1, 1], .005); mo.sub = 1;
  return out;
}
function handPrims(s, sh, F) {
  const S = [s * sh, 1.405, -.005], W = [S[0] + s * sa * (L1 + L2), S[1] - ca * (L1 + L2), S[2]], k = F ? .88 : 1, b = s > 0 ? 6 : 9;
  const al = (t, z, n = 0) => [W[0] + s * sa * t * k - s * ca * n * k, W[1] - ca * t * k - sa * n * k, W[2] + z * k], out = [];
  out.push(C(b, al(-.05, 0), al(.01, 0), .026 * k, .023 * k, [1, 1, 1], .015), C(b, al(.03, -.014), al(.08, -.02), .021 * k, .019 * k, [.75, 1, 1], .02), C(b, al(.03, .012), al(.08, .018), .022 * k, .019 * k, [.75, 1, 1], .02));
  for (let i = 0; i < 4; i++) { const z = .03 - i * .02, L = [.036, .041, .038, .03][i]; out.push(C(b, al(.088, z), al(.088 + L, z, .012), .0095 * k, .0088 * k, [1, 1, 1], .006), C(b, al(.088 + L, z, .012), al(.09 + L * .75, z, .042), .0088 * k, .0075 * k, [1, 1, 1], .005)); }
  out.push(C(b, al(.025, .024, .004), al(.058, .046, .016), .0125 * k, .0105 * k, [1, 1, 1], .014), C(b, al(.058, .046, .016), al(.085, .042, .032), .0105 * k, .0085 * k, [1, 1, 1], .006));
  return { prims: out, W };
}
const shoePrims = s => {
  const x = s * .1, b = s > 0 ? 12 : 15;
  return [C(b, [x, .05, -.05], [x, .05, -.02], .041, .043, [.92, 1, 1], .03), C(b, [x, .055, 0], [x + s * .008, .042, .13], .046, .038, [.98, .95, 1], .03), C(b, [x, .1, -.02], [x, .075, .02], .042, .04, [.95, 1, 1], .03), C(b, [x, .018, -.055], [x + s * .008, .018, .14], .042, .041, [1.02, .45, 1.03], .008)];
};

/* siatkowanie: surface nets */
function mesh(sd, lo, hi, h, keep) {
  const nx = Math.ceil((hi[0] - lo[0]) / h) + 1, ny = Math.ceil((hi[1] - lo[1]) / h) + 1, nz = Math.ceil((hi[2] - lo[2]) / h) + 1;
  const v = new Float32Array(nx * ny * nz), id = new Int32Array(nx * ny * nz).fill(-1), I = (i, j, k) => i + nx * (j + ny * k);
  const BS = 5, rad = BS * h * 1.05;
  for (let c = 0; c < nz; c += BS) for (let b = 0; b < ny; b += BS) for (let a = 0; a < nx; a += BS) {
    const far = sd(lo[0] + (a + 2) * h, lo[1] + (b + 2) * h, lo[2] + (c + 2) * h), skip = abs(far) > rad + .012;
    for (let k = c; k < min(nz, c + BS); k++) for (let j = b; j < min(ny, b + BS); j++) for (let i = a; i < min(nx, a + BS); i++) v[I(i, j, k)] = skip ? far : sd(lo[0] + i * h, lo[1] + j * h, lo[2] + k * h);
  }
  const pos = [], idx = [];
  for (let k = 0; k < nz - 1; k++) for (let j = 0; j < ny - 1; j++) for (let i = 0; i < nx - 1; i++) {
    let cx = 0, cy = 0, cz = 0, n = 0;
    const c = (a, b) => { const va = v[I(i + (a & 1), j + (a >> 1 & 1), k + (a >> 2))], vb = v[I(i + (b & 1), j + (b >> 1 & 1), k + (b >> 2))]; if ((va < 0) === (vb < 0)) return; const t = va / (va - vb); cx += lerp(a & 1, b & 1, t); cy += lerp(a >> 1 & 1, b >> 1 & 1, t); cz += lerp(a >> 2, b >> 2, t); n++; };
    for (const a of [0, 1, 2, 3, 4, 5, 6, 7]) { if (!(a & 1)) c(a, a | 1); if (!(a & 2)) c(a, a | 2); if (!(a & 4)) c(a, a | 4); }
    if (n) { id[I(i, j, k)] = pos.length / 3; pos.push(lo[0] + (i + cx / n) * h, lo[1] + (j + cy / n) * h, lo[2] + (k + cz / n) * h); }
  }
  const quad = (a, b, c, d, f) => { if (min(a, b, c, d) < 0) return; f ? idx.push(a, b, c, a, c, d) : idx.push(a, c, b, a, d, c); };
  for (let k = 1; k < nz - 1; k++) for (let j = 1; j < ny - 1; j++) for (let i = 1; i < nx - 1; i++) {
    const s = v[I(i, j, k)] < 0;
    if (s !== v[I(i + 1, j, k)] < 0) quad(id[I(i, j - 1, k - 1)], id[I(i, j, k - 1)], id[I(i, j, k)], id[I(i, j - 1, k)], s);
    if (s !== v[I(i, j + 1, k)] < 0) quad(id[I(i - 1, j, k - 1)], id[I(i - 1, j, k)], id[I(i, j, k)], id[I(i, j, k - 1)], s);
    if (s !== v[I(i, j, k + 1)] < 0) quad(id[I(i - 1, j - 1, k)], id[I(i, j - 1, k)], id[I(i, j, k)], id[I(i - 1, j, k)], s);
  }
  const nor = [], e = .0015;
  for (let i = 0; i < pos.length; i += 3) {
    let [x, y, z] = [pos[i], pos[i + 1], pos[i + 2]];
    let gx = sd(x + e, y, z) - sd(x - e, y, z), gy = sd(x, y + e, z) - sd(x, y - e, z), gz = sd(x, y, z + e) - sd(x, y, z - e); const l = sqrt(gx * gx + gy * gy + gz * gz) || 1; gx /= l; gy /= l; gz /= l;
    const d = max(-h, min(h, sd(x, y, z))); pos[i] -= gx * d; pos[i + 1] -= gy * d; pos[i + 2] -= gz * d; nor.push(gx, gy, gz);
  }
  return { pos, nor, idx };
}

function skinWeights(prims, x, y, z) {
  const d = new Array(16).fill(9);
  for (const q of prims) { if (q.sub) continue; if (q.bone >= 4 && (q.a[0] > 0) !== (x > 0)) continue; d[q.bone] = min(d[q.bone], evalPrim(q, x, y, z)); }
  const mn = min(...d), w = d.map((e, i) => [exp(-(e - mn) / .014), i]).sort((a, b) => b[0] - a[0]).slice(0, 4), s = w.reduce((a, b) => a + b[0], 0);
  return [w.map(e => e[1]), w.map(e => e[0] / s)];
}
function buildBody(v, q) { // q = mnożnik rozdzielczości
  const { prims, sh } = bodyPrims(v), F = v.sex === 'f', pos = [], nor = [], idx = [], si = [], sw = [], aS = [];
  const push = (m, mat, wf) => {
    const o = pos.length / 3; for (const e of m.pos) pos.push(e); for (const e of m.nor) nor.push(e); for (const i of m.idx) idx.push(i + o);
    for (let i = 0; i < m.pos.length; i += 3) { const [a, b] = wf(m.pos[i], m.pos[i + 1], m.pos[i + 2]); si.push(...a); sw.push(...b); let arm = 0; a.forEach((bn, j) => { if (bn >= 4 && bn <= 9) arm += b[j]; }); aS.push(mat, arm > .5 ? 1 : 0); }
  };
  const bf = field(prims); push(mesh((x, y, z) => max(bf(x, y, z), y - 1.53, .085 - y), [-.47, .05, -.25], [.47, 1.56, .29], .0165 * q), 0, (x, y, z) => skinWeights(prims, x, y, z));
  const rigid = b => () => [[b, 0, 0, 0], [1, 0, 0, 0]];
  const hf = field(headPrims(v.sex)); push(mesh((x, y, z) => max(hf(x, y, z), 1.505 - y), [-.11, 1.49, -.135], [.11, 1.8, .14], .0052 * q), 3, rigid(3));
  for (const s of [1, -1]) {
    const h = handPrims(s, sh, F), W = h.W; push(mesh(field(h.prims), [W[0] - .09, W[1] - .16, -.08], [W[0] + .09, W[1] + .07, .08], .0052 * q), 1, rigid(s > 0 ? 6 : 9));
    const sf = field(shoePrims(s)); push(mesh((x, y, z) => max(sf(x, y, z), -y, y - .128), [s * .1 - .07, -.02, -.12], [s * .1 + .07, .15, .2], .0085 * q), 2, rigid(s > 0 ? 12 : 15));
  }
  const g = new THREE.BufferGeometry(); const f = (n, a, k) => g.setAttribute(n, new THREE.Float32BufferAttribute(a, k));
  f('position', pos, 3); f('normal', nor, 3); f('aS', aS, 2); f('skinWeight', sw, 4); g.setAttribute('skinIndex', new THREE.Uint16BufferAttribute(si, 4)); g.setIndex(idx);
  g.boundingSphere = new THREE.Sphere(new THREE.Vector3(0, .9, 0), 1.4); return g;
}
function buildHair(sex, style, q) {
  const hf = field(headPrims(sex)), t = { short: .005, quiff: .005, pony: .007, bun: .007, bob: .015 }[style];
  const extra = { short: [], quiff: [C(3, [0, 1.785, .055], [0, 1.79, -.03], .024, .02, [2.2, 1, 1], .03)], pony: [C(3, [0, 1.735, -.105], [0, 1.72, -.145], .017, .024, [1, 1, 1], .015), C(3, [0, 1.71, -.15], [0, 1.53, -.165], .027, .009, [1, 1, .85], .02)], bun: [C(3, [0, 1.765, -.095], null, .036, undefined, [1, 1, 1], .015)], bob: [C(3, [.07, 1.65, -.02], [.066, 1.575, -.005], .022, .017, [.7, 1, 1.6], .03), C(3, [-.07, 1.65, -.02], [-.066, 1.575, -.005], .022, .017, [.7, 1, 1.6], .03), C(3, [-.035, 1.62, -.08], [.035, 1.62, -.08], .035, .035, [1, 1.7, 1], .04)] }[style];
  const pts = style === 'bob' ? [[-.13, 1.545], [-.02, 1.55], [.035, 1.6], [.052, 1.7], [.066, 1.73], [.14, 1.742]] : [[-.13, 1.585], [-.06, 1.595], [-.03, 1.635], [.012, 1.655], [.024, 1.668], [.036, 1.71], [.06, 1.738], [.14, 1.744]];
  const line = z => { for (let i = 1; i < pts.length; i++) if (z < pts[i][0]) { const [a, b] = [pts[i - 1], pts[i]]; return lerp(a[1], b[1], max(0, (z - a[0]) / (b[0] - a[0]))); } return 1.744; };
  const sd = (x, y, z) => { const top = max(0, (y - 1.72) / .06); let d = hf(x, y, z) - t * (1 + top * (style === 'short' ? 2.6 : style === 'quiff' ? 1.8 : .5)) - .0012 * sin(x * 260 + z * 40) * (y > 1.66 ? 1 : .4); d = -smin(-d, -(line(z) - y) * .7, .012); for (const e of extra) d = smin(d, evalPrim(e, x, y, z), e.k); return d; };
  const m = mesh(sd, [-.12, 1.49, -.21], [.12, 1.84, .15], .0056 * q), g = new THREE.BufferGeometry();
  for (let i = 1; i < m.pos.length; i += 3) m.pos[i] -= 1.54;
  g.setAttribute('position', new THREE.Float32BufferAttribute(m.pos, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(m.nor, 3)); g.setIndex(m.idx); return g;
}

/* ================= MATERIAŁY ================= */
const NOISE = `float h3(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float ns(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
vec3 bmp(vec3 n,vec3 vp,float h){vec3 a=dFdx(vp),b=dFdy(vp),r1=cross(b,n),r2=cross(n,a);float d=dot(a,r1);return normalize(abs(d)*n-sign(d)*(dFdx(h)*r1+dFdy(h)*r2));}`;
const CLOTH = `uniform float uSleeve,uWaist,uPant,uLoose,uTank;varying vec3 vR;varying vec2 vS;
float cloth(vec3 p,vec2 s){ if(s.x>2.5)return 0.; if(s.x>1.5)return p.y<.027?5.:4.; if(s.x>.5)return 0.;
 float t=(abs(p.x)-.18)*${sa.toFixed(4)}+(1.405-p.y)*${ca.toFixed(4)};
 if(s.y>.5&&p.y<1.44) return (uTank<.5&&t<uSleeve)?1.:0.;
 if(p.y>uWaist){ if(p.y>1.36&&length(vec2(p.x,(p.y-1.49)*mix(1.9,.82,smoothstep(-.05,.045,p.z))))<.071)return 0.; if(uTank>.5&&p.y>1.24&&abs(p.x)>.118+pow(max(0.,(1.4-p.y)/.16),2.)*.06)return 0.; return 1.; }
 if(p.y>uPant)return 2.; return p.y<.175?3.:0.; }`;
const DISP = `float c_=cloth(position,aS);float dd=0.;if(c_>.5&&c_<1.5){float t_=(abs(position.x)-.18)*0.2955+(1.405-position.y)*0.9553;dd=.005+uLoose*(aS.y>.5?.011*smoothstep(.02,.11,t_)*smoothstep(0.,.035,uSleeve-t_):.02*smoothstep(1.3,1.0,position.y));}else if(c_>1.5&&c_<2.5)dd=.004+uLoose*.022*smoothstep(.95,max(.5,uPant),position.y);else if(c_>2.5&&c_<3.5)dd=.004;transformed+=normal*dd;`;
export function personMaterial(u) {
  const m = new THREE.MeshStandardMaterial({ roughness: .6 }); m.uniforms_ = u;
  m.onBeforeCompile = s => {
    Object.assign(s.uniforms, u);
    s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nattribute vec2 aS;\n' + CLOTH).replace('#include <begin_vertex>', '#include <begin_vertex>\nvR=position;vS=aS;' + DISP);
    s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nuniform vec3 uSkin,uShirt,uPants,uShoe,uHairC,uIris;uniform float uBlink,uBeard,uBuzz,uStripe,uFem;float rg_;float bh_;\n' + NOISE + CLOTH)
      .replace('#include <color_fragment>', `
      float c=cloth(vR,vS);vec3 col;rg_=.85;bh_=0.;vec3 p=vR;
      if(c<.5){ float n=ns(p*38.),n2=ns(p*420.);col=uSkin*(.93+.12*n);col=mix(col,col*vec3(1.08,.86,.82),.35*ns(p*14.));rg_=.5+.14*n;bh_=n2*.00022;
        if(vS.x>2.5){ float ax=abs(p.x);
          col=mix(col,col*vec3(1.1,.78,.74),.5*smoothstep(.03,.0,length(p-vec3(sign(p.x)*.042,1.632,.08)))+.45*smoothstep(.02,.0,length(p-vec3(0.,1.634,.118)))+.35*smoothstep(.07,.085,ax));
          float br=smoothstep(.0042+.002*(1.-uFem),.0015,abs(p.y-(1.6865+.10*(ax-.014)-6.*pow(max(0.,ax-.036),2.)*(p.y>0.?1.:0.)-.0)))*smoothstep(.010,.016,ax)*smoothstep(.054,.046,ax)*step(.05,p.z);
          col=mix(col,uHairC*.8,br*(.65+.35*ns(vec3(p.x*900.,p.y*300.,1.))));
          if(p.z>.07){ vec2 e=vec2(ax-${EYE[0]},p.y-${EYE[1]});float op=max(.02,uBlink);float w=1.-pow(abs(e.x)/.0148,2.);float up=.0066*op*w,lo=-.0052*op*w;
            if(w>0.&&e.y<up&&e.y>lo){float d=length(e-vec2(0.,.0004));col=mix(vec3(.86,.84,.82),vec3(.75,.45,.42),smoothstep(.009,.015,abs(e.x))*.5);if(d<.0062)col=uIris*(.6+.8*d/.0062);if(d<.0027)col=vec3(.01);if(length(e-vec2(.0018,.0022))<.0011)col=vec3(1.6);col*=.72+.28*smoothstep(up,up-.003,e.y);rg_=.08;}
            else if(w>0.&&e.y>=up&&e.y<up+.0013+.0009*uFem)col=mix(col,vec3(.05,.03,.025),.8);
            else if(w>-.6&&abs(e.y)<.012)col*=.88; }
          float lw=1.-pow(ax/.024,2.);if(p.z>.07&&lw>0.){float ly=p.y-1.5982;float lip=smoothstep(.0098*sqrt(lw)+.0005,.0098*sqrt(lw)-.0015,ly)*smoothstep(-.0112*sqrt(lw)-.0005,-.0112*sqrt(lw)+.0015,ly);col=mix(col,uSkin*vec3(.86,.5,.48),lip*(.55+.3*uFem));rg_=mix(rg_,.36,lip);col*=1.-.65*smoothstep(.0011,.0003,abs(ly))*lw;}
          if(length(vec2(ax-.0065,p.y-1.6262))<.0034&&p.z>.1)col*=.5;
          float bd=uBeard*smoothstep(1.632,1.612,p.y-ax*.35)*smoothstep(1.535,1.555,p.y+max(0.,p.z)*.15)*step(-.0,p.z+.01)*smoothstep(.022,.027,length(vec2(ax,(p.y-1.598)*1.5)));col=mix(col,uHairC*.75,bd*(.45+.55*ns(p*520.)));
          float bz=uBuzz*smoothstep(1.728,1.738,p.y+max(0.,.045-p.z)*1.4-smoothstep(.0,-.04,p.z)*.0)*step(p.z,.11);if(p.y<1.6&&p.z<-.03)bz*=smoothstep(1.575,1.59,p.y);if(ax>.0725&&p.y<1.7&&p.z>-.035&&p.z<.012)bz=0.;col=mix(col,uHairC,bz*(.5+.4*ns(p*600.)));
        } }
      else if(c<1.5){ col=uShirt;float w=ns(p*vec3(11.,7.,11.));bh_=w*.006*(.3+uLoose)+ns(p*900.)*.00025; if(uStripe>.5&&vS.y<.5&&p.y>1.225&&p.y<1.265)col=mix(vec3(.93),uShirt,.05); if(uStripe>1.5&&p.z>0.&&abs(p.y-1.35)<.012&&abs(p.x-.07)<.03)col=vec3(.95); if(p.y<uWaist+.012&&vS.y<.5)col*=.82; }
      else if(c<2.5){ col=uPants;bh_=ns(p*vec3(14.,6.,14.))*.005*(.35+uLoose)+ns(p*900.)*.0002; if(uLoose>.5&&abs(abs(p.x)-.175)<.02&&abs(p.z)<.012)col=vec3(.9); }
      else if(c<3.5){ col=vec3(.88)*(.9+.1*sin(p.y*900.)); }
      else if(c<4.5){ col=uShoe;rg_=.6;float lz=smoothstep(.0,.02,p.z)*smoothstep(.11,.09,p.z);if(abs(p.x)>.0&&lz>0.&&p.y>.07&&abs(abs(p.x)-.103)<.02)col=mix(col,vec3(.9),step(.5,fract(p.z*62.))*.9);if(p.y>.1)col*=.6;bh_=ns(p*700.)*.0004; }
      else { col=vec3(.9,.89,.86);rg_=.55;if(p.y<.008)col*=.4; }
      diffuseColor.rgb=col;`)
      .replace('#include <roughnessmap_fragment>', 'float roughnessFactor=rg_;').replace('#include <normal_fragment_maps>', '#include <normal_fragment_maps>\nnormal=bmp(normal,-vViewPosition,bh_);');
  };
  m.customProgramCacheKey = () => 'person'; return m;
}
export function hairMaterial(u) {
  const m = new THREE.MeshStandardMaterial({ roughness: .5 });
  m.onBeforeCompile = s => {
    s.uniforms.uHairC = u.uHairC; s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 vR;').replace('#include <begin_vertex>', '#include <begin_vertex>\nvR=position;');
    s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nvarying vec3 vR;uniform vec3 uHairC;float hh_;\n' + NOISE)
      .replace('#include <color_fragment>', `float an=atan(vR.x,vR.z+.02);hh_=ns(vec3(an*46.,vR.y*22.,vR.z*16.))*.6+ns(vec3(an*120.,vR.y*30.,vR.x*60.))*.4;diffuseColor.rgb=uHairC*(.55+.9*hh_);`)
      .replace('#include <normal_fragment_maps>', '#include <normal_fragment_maps>\nnormal=bmp(normal,-vViewPosition,hh_*.0035);');
  }; m.customProgramCacheKey = () => 'hair'; return m;
}

/* ================= POSTAĆ ================= */
const VARS = [{ sex: 'm', m: .35, f: .1 }, { sex: 'm', m: 1, f: .1 }, { sex: 'm', m: .3, f: .95 }, { sex: 'f', m: .1, f: 0 }, { sex: 'f', m: .3, f: .55 }];
const LIB = { body: [], hair: {} };
export async function buildHumans(progress) {
  for (let i = 0; i < VARS.length; i++) { await progress(i / 7); LIB.body.push([buildBody(VARS[i], 1), buildBody(VARS[i], 2.3)]); }
  await progress(5 / 7); for (const [s, l] of [['m', ['short', 'quiff']], ['f', ['pony', 'bun', 'bob']]]) for (const h of l) LIB.hair[h] = [buildHair(s, h, 1), buildHair(s, h, 2)];
}
const pick = a => a[Math.random() * a.length | 0], lin = c => new THREE.Color(c);
const SKINS = ['#e8b796', '#dfa884', '#f0c6a8', '#d39b74', '#e3b08e', '#b97f58', '#8a5a3c', '#5e3b28'], HAIRS = ['#1b1410', '#2d1f16', '#4a3020', '#6b4a2c', '#a57d49', '#c9a666', '#7a3a1e', '#77736e'];
const Q = () => new THREE.Quaternion(), V = () => new THREE.Vector3();
const _q = Q(), _q2 = Q(), _m = new THREE.Matrix4(), X = V(), Y = V(), Z = V(), T = V(), D = V(), PO = V(), E = V(), S0 = V(), XA = new THREE.Vector3(1, 0, 0), YA = new THREE.Vector3(0, 1, 0), ZA = new THREE.Vector3(0, 0, 1);
const basis = (out, dir, pole) => { Y.copy(dir).negate(); X.crossVectors(Y, pole); if (X.lengthSq() < 1e-6) X.set(1, 0, 0); X.normalize(); Z.crossVectors(X, Y); return out.setFromRotationMatrix(_m.makeBasis(X, Y, Z)); };

export class Person {
  constructor(o = {}) {
    this.sex = o.sex || (Math.random() < .55 ? 'm' : 'f'); const F = this.sex === 'f';
    this.vi = o.vi ?? (F ? pick([3, 3, 4]) : pick([0, 0, 1, 2])); const v = VARS[this.vi], sh = bodyPrims(v).sh;
    this.scale = o.scale || (F ? .92 + Math.random() * .06 : .98 + Math.random() * .07);
    const U = x => ({ value: x }), beard = !F && Math.random() < .45 ? .5 + Math.random() * .5 : 0; this.hairStyle = F ? pick(['pony', 'pony', 'bun', 'bob']) : pick(['short', 'short', 'quiff', 'buzz', 'bald']);
    this.u = { uSkin: U(lin(pick(SKINS))), uShirt: U(lin('#888')), uPants: U(lin('#222')), uShoe: U(lin('#fff')), uHairC: U(lin(pick(HAIRS))), uIris: U(lin(pick(['#3b2413', '#4d6b7d', '#54683f', '#5b3a1c']))), uBlink: U(1), uBeard: U(beard), uBuzz: U(this.hairStyle === 'buzz' ? 1 : 0), uStripe: U(0), uFem: U(F ? 1 : 0), uSleeve: U(.17), uWaist: U(.93), uPant: U(.55), uLoose: U(1), uTank: U(0) };
    this.obj = new THREE.Group(); this.obj.scale.setScalar(this.scale);
    const B = this.b = []; for (let i = 0; i < 16; i++) B.push(new THREE.Bone());
    const par = [-1, 0, 1, 2, 2, 4, 5, 2, 7, 8, 0, 10, 11, 0, 13, 14];
    this.off = [[0, .92, 0], [0, .08, 0], [0, .2, 0], [0, .34, 0], [sh, .205, -.005], [0, -L1, 0], [0, -L2, 0], [-sh, .205, -.005], [0, -L1, 0], [0, -L2, 0], [.095, 0, 0], [0, -T1, 0], [0, -T2, 0], [-.095, 0, 0], [0, -T1, 0], [0, -T2, 0]];
    B.forEach((b, i) => { b.position.set(...this.off[i]); if (par[i] >= 0) B[par[i]].add(b); }); B[4].quaternion.setFromAxisAngle(ZA, ARM); B[7].quaternion.setFromAxisAngle(ZA, -ARM);
    this.mesh = new THREE.SkinnedMesh(LIB.body[this.vi][0], personMaterial(this.u)); this.mesh.castShadow = this.mesh.receiveShadow = true;
    this.mesh.add(B[0]); this.mesh.updateMatrixWorld(true); this.mesh.bind(new THREE.Skeleton(B)); this.mesh.boundingSphere = new THREE.Sphere(new THREE.Vector3(0, .9, 0), 1.5); this.obj.add(this.mesh);
    if (LIB.hair[this.hairStyle]) { this.hair = new THREE.Mesh(LIB.hair[this.hairStyle][0], hairMaterial(this.u)); this.hair.castShadow = true; this.hair.receiveShadow = true; B[3].add(this.hair); }
    this.p = new Float32Array(NP); this.from = new Float32Array(NP); this.tgt = new Float32Array(NP); P.reset(this.p); this.blend = 1; this.blinkT = Math.random() * 4;
    this.gym = this.randomGym(); this.street = this.randomStreet(); this.wear(this.street);
  }
  randomGym() {
    const F = this.sex === 'f'; return { shirt: pick(['#c9cbd0', '#24272c', '#8a1f22', '#1d4d8f', '#e9e6df', '#2f5c46', '#d96a2b', '#5a3f7d', '#0f8b8d', '#d9a62b', ...(F ? ['#c25b80', '#8fb5b0'] : [])]), pants: F ? pick(['#17181b', '#23304a', '#4b2e44', '#3a4046']) : pick(['#1a1b1e', '#2b3340', '#50555c', '#6d1f1f']), shoe: pick(['#f2f2f0', '#1d1d1f', '#d4372c', '#2b63b8', '#e8b23a']), sleeve: .17, waist: F ? .955 : .925, pant: F ? pick([.16, .16, .6]) : .54, loose: F ? .15 : .9, tank: Math.random() < (F ? .7 : .3) ? 1 : 0, stripe: Math.random() < .25 ? 1 : 0 };
  }
  randomStreet() { return { shirt: pick(['#3d4248', '#6e675d', '#22354f', '#7b2f2a', '#c7bfae', '#3f5a45', '#8f8f94']), pants: pick(['#2a3a55', '#1f2126', '#3b4d6b', '#6a5e4c']), shoe: pick(['#f0efec', '#2a2320', '#5a5a5e']), sleeve: .9, waist: .915, pant: .1, loose: .8, tank: 0, stripe: 0 }; }
  wear(o) { const u = this.u; u.uShirt.value.set(o.shirt); u.uPants.value.set(o.pants); u.uShoe.value.set(o.shoe); u.uSleeve.value = o.sleeve; u.uWaist.value = o.waist; u.uPant.value = o.pant; u.uLoose.value = o.loose; u.uTank.value = o.tank; u.uStripe.value = o.stripe; }
  lod(far) { const i = far ? 1 : 0; if (this._l === i) return; this._l = i; this.mesh.geometry = LIB.body[this.vi][i]; if (this.hair) this.hair.geometry = LIB.hair[this.hairStyle][i]; }
  /** start płynnego przejścia do nowej pozy */
  cut(d = .45) { this.from.set(this.p); this.blend = 0; this.bd = d; }
  /** fn wypełnia tablicę pozy; local=true => współrzędne w metrach sprzętu */
  animate(dt, fn, local) {
    const t = this.tgt; P.reset(t); fn(t);
    if (local) { const k = 1 / this.scale; t[HX] *= k; t[HY] *= k; t[HZ] *= k; for (let i = HA; i < FT + 6; i++) t[i] *= k; }
    if (this.blend < 1) { this.blend = min(1, this.blend + dt / this.bd); const w = this.blend * this.blend * (3 - 2 * this.blend); for (let i = 0; i < NP; i++) this.p[i] = lerp(this.from[i], t[i], w); } else this.p.set(t);
    this.blinkT -= dt; if (this.blinkT < 0) this.blinkT = 2 + Math.random() * 4; this.u.uBlink.value = this.blinkT < .14 ? abs(this.blinkT - .07) / .07 : 1;
    this.solve();
  }
  solve() {
    const p = this.p, B = this.b, W = this.W ||= B.map(Q), PS = this.PS ||= B.map(V), O = this.off;
    PS[0].set(p[HX], p[HY], p[HZ]); W[0].setFromAxisAngle(YA, p[HYW]).multiply(_q.setFromAxisAngle(XA, p[HP])).multiply(_q.setFromAxisAngle(ZA, p[HRL])); B[0].position.copy(PS[0]); B[0].quaternion.copy(W[0]);
    const ch = (i, par, lq) => { B[i].quaternion.copy(lq); W[i].copy(W[par]).multiply(lq); PS[i].set(...O[i]).applyQuaternion(W[par]).add(PS[par]); };
    ch(1, 0, _q2.setFromAxisAngle(XA, p[SP])); ch(2, 1, _q2.setFromAxisAngle(YA, p[CYW]).multiply(_q.setFromAxisAngle(XA, p[CP]))); ch(3, 2, _q2.setFromAxisAngle(YA, p[HEY]).multiply(_q.setFromAxisAngle(XA, p[HEP])));
    for (const s of [0, 1]) {
      this.limb(4 + s * 3, 2, L1, L2, HA + s * 3, EP + s * 3, -1); B[6 + s * 3].quaternion.identity();
      const f = 10 + s * 3; this.limb(f, 0, T1, T2, FT + s * 3, KP + s * 3, 1);
      const yaw = (s ? -1 : 1) * .1; _q2.setFromAxisAngle(YA, yaw + p[HYW] * .3).multiply(_q.setFromAxisAngle(XA, p[s ? FPR : FPL])); B[f + 2].quaternion.copy(_q.copy(W[f + 1]).invert()).multiply(_q2);
    }
  }
  limb(i, par, a, b, ti, pi, sg) {
    const p = this.p, B = this.b, W = this.W; S0.set(...this.off[i]); T.set(p[ti], p[ti + 1], p[ti + 2]);
    if (sg < 0) { const up = max(0, min(1, (T.y - this.PS[2].y - .25) * 2.2)); if (abs(p[HP]) < 1) S0.y += .045 * up; }
    B[i].position.copy(S0); S0.applyQuaternion(W[par]).add(this.PS[par]); D.copy(T).sub(S0); let d = D.length(); const mx = (a + b) * .998; D.divideScalar(d || 1); d = max(abs(a - b) + .02, min(mx, d));
    PO.set(p[pi], p[pi + 1], p[pi + 2]); PO.addScaledVector(D, -PO.dot(D)); if (PO.lengthSq() < 1e-5) PO.set(0, 0, sg); PO.normalize();
    const c = (a * a + d * d - b * b) / (2 * a * d), h = a * sqrt(max(0, 1 - c * c)); E.copy(S0).addScaledVector(D, a * c).addScaledVector(PO, h); T.copy(S0).addScaledVector(D, d);
    PO.multiplyScalar(sg); const u = D.subVectors(E, S0).normalize(); basis(W[i], u, PO); const l = D.subVectors(T, E).normalize(); basis(W[i + 1], l, PO);
    B[i].quaternion.copy(_q.copy(W[par]).invert()).multiply(W[i]); B[i + 1].quaternion.copy(_q.copy(W[i]).invert()).multiply(W[i + 1]);
  }
  dispose() { this.mesh.material.dispose(); this.hair?.material.dispose(); this.mesh.skeleton.dispose(); }
}

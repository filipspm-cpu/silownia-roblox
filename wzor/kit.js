// Materiały PBR, proceduralne tekstury i "zestaw warsztatowy" do budowania modeli.
import * as THREE from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

let seed = 7;
export const srand = () => { seed = (seed * 16807) % 2147483647; return seed / 2147483647; };

export function canvasTex(w, h, draw, { srgb = true, repeat = true } = {}) {
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  draw(c.getContext('2d'), w, h);
  const t = new THREE.CanvasTexture(c);
  if (srgb) t.colorSpace = THREE.SRGBColorSpace;
  if (repeat) t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.anisotropy = 8;
  return t;
}
const hex = (r, g, b) => `rgb(${r | 0},${g | 0},${b | 0})`;
function grain(x, w, h, amt) {
  const d = x.getImageData(0, 0, w, h);
  for (let i = 0; i < d.data.length; i += 4) {
    const n = (srand() - .5) * amt;
    d.data[i] += n; d.data[i + 1] += n; d.data[i + 2] += n;
  }
  x.putImageData(d, 0, 0);
}
function blotch(x, w, h, n, rgb, a, r) {
  for (let i = 0; i < n; i++) {
    const cx = srand() * w, cy = srand() * h, rr = r * (.4 + srand());
    for (const ox of [-w, 0, w]) for (const oy of [-h, 0, h]) {
      if (cx + ox + rr < 0 || cx + ox - rr > w || cy + oy + rr < 0 || cy + oy - rr > h) continue;
      const g = x.createRadialGradient(cx + ox, cy + oy, 0, cx + ox, cy + oy, rr);
      g.addColorStop(0, `rgba(${rgb},${a})`); g.addColorStop(1, `rgba(${rgb},0)`);
      x.fillStyle = g; x.fillRect(cx + ox - rr, cy + oy - rr, rr * 2, rr * 2);
    }
  }
}
const T = {
  rubber: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#26282b'; x.fillRect(0, 0, w, h);
    for (let i = 0; i < 2600; i++) {
      x.fillStyle = ['#4b5057', '#3a3e44', '#6b7076', '#33363b', '#15171a'][srand() * 5 | 0];
      x.beginPath(); x.ellipse(srand() * w, srand() * h, .8 + srand() * 1.8, .6 + srand() * 1.2, srand() * 3, 0, 7); x.fill();
    }
    grain(x, w, h, 14);
    x.strokeStyle = 'rgba(0,0,0,.55)'; x.lineWidth = 2; x.strokeRect(0, 0, w, h);
  }),
  wood: () => canvasTex(1024, 1024, (x, w, h) => {
    const n = 8, pw = w / n;
    for (let i = 0; i < n; i++) {
      let y = -srand() * 400;
      while (y < h) {
        const L = 380 + srand() * 300, s = srand();
        x.fillStyle = hex(172 + s * 26, 128 + s * 22, 84 + s * 18); x.fillRect(i * pw, y, pw, L);
        x.save(); x.beginPath(); x.rect(i * pw, y, pw, L); x.clip();
        for (let k = 0; k < 34; k++) {
          x.strokeStyle = `rgba(${90 + srand() * 40},${55 + srand() * 20},25,${.05 + srand() * .13})`; x.lineWidth = .6 + srand() * 2;
          const gx = i * pw + srand() * pw; x.beginPath(); x.moveTo(gx, y);
          x.bezierCurveTo(gx + (srand() - .5) * 26, y + L * .3, gx + (srand() - .5) * 26, y + L * .6, gx + (srand() - .5) * 18, y + L); x.stroke();
        }
        x.restore();
        x.strokeStyle = 'rgba(50,28,10,.55)'; x.lineWidth = 1.6; x.strokeRect(i * pw, y, pw, L);
        y += L;
      }
    }
    grain(x, w, h, 9);
  }),
  concrete: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#a5a49f'; x.fillRect(0, 0, w, h);
    blotch(x, w, h, 40, '80,80,78', .12, 90); blotch(x, w, h, 40, '215,212,205', .12, 80); grain(x, w, h, 20);
  }),
  plaster: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#e9e6df'; x.fillRect(0, 0, w, h);
    blotch(x, w, h, 26, '190,186,176', .10, 120); grain(x, w, h, 9);
  }),
  brick: () => canvasTex(1024, 1024, (x, w, h) => {
    x.fillStyle = '#9b948a'; x.fillRect(0, 0, w, h);
    const bw = 128, bh = 42.66;
    for (let r = 0; r < 24; r++) for (let c = -1; c < 8; c++) {
      const s = srand(), k = srand() < .1 ? .7 : 1;
      const bx = c * bw + (r % 2) * bw / 2;
      if (bx < 0 && r % 2 === 0) continue;
      x.fillStyle = hex((118 + s * 46) * k, (58 + s * 26) * k, (44 + s * 18) * k);
      x.beginPath(); x.roundRect(bx + 3, r * bh + 3, bw - 6, bh - 6, 3); x.fill();
    }
    blotch(x, w, h, 50, '40,25,20', .10, 60); grain(x, w, h, 26);
  }),
  asphalt: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#46474a'; x.fillRect(0, 0, w, h);
    for (let i = 0; i < 5000; i++) { const g = 40 + srand() * 90; x.fillStyle = `rgba(${g},${g},${g},.5)`; x.fillRect(srand() * w, srand() * h, 1.6, 1.6); }
    blotch(x, w, h, 20, '20,20,22', .16, 90);
  }),
  paving: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#77756f'; x.fillRect(0, 0, w, h);
    for (let r = 0; r < 4; r++) for (let c = -1; c < 3; c++) {
      const g = 158 + srand() * 26; x.fillStyle = hex(g, g - 2, g - 8);
      x.fillRect(c * 256 + (r % 2) * 128 + 2, r * 128 + 2, 252, 124);
    }
    blotch(x, w, h, 24, '70,68,60', .10, 70); grain(x, w, h, 20);
  }),
  grass: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#56733a'; x.fillRect(0, 0, w, h);
    for (let i = 0; i < 9000; i++) {
      x.strokeStyle = hex(58 + srand() * 60, 92 + srand() * 60, 34 + srand() * 30); x.lineWidth = 1;
      const a = srand() * w, b = srand() * h; x.beginPath(); x.moveTo(a, b); x.lineTo(a + (srand() - .5) * 6, b - 3 - srand() * 6); x.stroke();
    }
  }),
  tile: () => canvasTex(512, 512, (x, w, h) => {
    x.fillStyle = '#b9b8b3'; x.fillRect(0, 0, w, h);
    for (let r = 0; r < 4; r++) for (let c = 0; c < 4; c++) { const g = 222 + srand() * 16; x.fillStyle = hex(g, g, g - 3); x.fillRect(c * 128 + 2, r * 128 + 2, 124, 124); }
    grain(x, w, h, 6);
  }),
  leather: () => canvasTex(256, 256, (x, w, h) => {
    x.fillStyle = '#808080'; x.fillRect(0, 0, w, h);
    for (let i = 0; i < 1400; i++) { const g = 90 + srand() * 90; x.strokeStyle = `rgba(${g},${g},${g},.5)`; x.beginPath(); x.arc(srand() * w, srand() * h, 2 + srand() * 5, srand() * 6, srand() * 6 + 2); x.stroke(); }
  }, { srgb: false }),
  brushed: () => canvasTex(256, 256, (x, w, h) => {
    x.fillStyle = '#909090'; x.fillRect(0, 0, w, h);
    for (let i = 0; i < 900; i++) { const g = 110 + srand() * 90; x.fillStyle = `rgba(${g},${g},${g},.25)`; x.fillRect(0, srand() * h, w, .8); }
  }, { srgb: false }),
};
const tx = {};
export const tex = n => tx[n] ||= T[n]();
const texRep = (n, r) => { const t = tex(n).clone(); t.repeat.set(r, r); t.needsUpdate = true; return t; };

// Ekrany urządzeń
export const screenTex = draw => canvasTex(512, 288, draw, { repeat: false });
const scCardio = () => screenTex((x, w, h) => {
  x.fillStyle = '#071017'; x.fillRect(0, 0, w, h);
  const g = x.createLinearGradient(0, h, 0, 90); g.addColorStop(0, '#0d3a3f'); g.addColorStop(1, '#2fd2a5');
  for (let i = 0; i < 22; i++) { const v = 40 + 70 * Math.abs(Math.sin(i * .5)) + (i % 3) * 14; x.fillStyle = g; x.fillRect(24 + i * 21.4, 220 - v, 16, v); }
  x.fillStyle = '#eafff8'; x.font = '700 54px Bahnschrift,Arial'; x.fillText('9,2', 24, 62); x.fillText('4:35', 200, 62); x.fillText('312', 390, 62);
  x.font = '20px Arial'; x.fillStyle = '#7fb5ab'; x.fillText('km/h', 118, 62); x.fillText('tempo', 325, 62); x.fillText('kcal', 466, 90);
  x.fillStyle = '#ff5a43'; x.fillRect(24, 240, 200, 26); x.fillStyle = '#19343a'; x.fillRect(236, 240, 252, 26);
});
const scTV = () => screenTex((x, w, h) => {
  const g = x.createLinearGradient(0, 0, w, h); g.addColorStop(0, '#0c5c8c'); g.addColorStop(1, '#0b1d3a'); x.fillStyle = g; x.fillRect(0, 0, w, h);
  x.fillStyle = '#2f8f45'; x.beginPath(); x.moveTo(0, 130); x.lineTo(w, 100); x.lineTo(w, h); x.lineTo(0, h); x.fill();
  x.strokeStyle = 'rgba(255,255,255,.7)'; x.lineWidth = 3; x.beginPath(); x.ellipse(256, 190, 70, 26, 0, 0, 7); x.moveTo(256, 112); x.lineTo(256, h); x.stroke();
  for (let i = 0; i < 12; i++) { x.fillStyle = i % 2 ? '#e33' : '#fff'; x.fillRect(40 + i * 36, 140 + (i * 53 % 90), 7, 17); }
  x.fillStyle = 'rgba(5,10,20,.85)'; x.fillRect(18, 16, 210, 36); x.fillStyle = '#fff'; x.font = '700 22px Arial'; x.fillText('BIA 2 : 1 CZE  67\'', 30, 42);
});
const scCode = () => screenTex((x, w, h) => {
  x.fillStyle = '#14171c'; x.fillRect(0, 0, w, h); x.fillStyle = '#1d2128'; x.fillRect(0, 0, 90, h);
  for (let i = 0; i < 17; i++) { let p = 106 + (i % 4) * 18; for (let k = 0; k < 4; k++) { const l = 20 + srand() * 70; x.fillStyle = ['#7cc7ff', '#ffb86b', '#9be28a', '#d3d7de', '#c79bff'][srand() * 5 | 0]; x.fillRect(p, 14 + i * 16, l, 6); p += l + 8; } }
});

const S = o => new THREE.MeshStandardMaterial(o);
export const M = {};
export function initMaterials() {
  const lb = texRep('leather', 5), br = texRep('brushed', 2);
  Object.assign(M, {
    black: S({ color: 0x1b1d20, metalness: .45, roughness: .42 }),
    grey: S({ color: 0x73787e, metalness: .7, roughness: .38 }),
    silver: S({ color: 0xb9bdc1, metalness: .95, roughness: .3, roughnessMap: br }),
    chrome: S({ color: 0xe6e8ea, metalness: 1, roughness: .12 }),
    iron: S({ color: 0x2b2d30, metalness: .75, roughness: .55 }),
    rubber: S({ color: 0x17181a, roughness: .92 }),
    belt: S({ color: 0x232527, roughness: .95, map: canvasTex(64, 256, (x, w, h) => { x.fillStyle = '#888'; x.fillRect(0, 0, w, h); x.fillStyle = '#777'; for (let i = 0; i < h; i += 8) x.fillRect(0, i, w, 3); x.fillStyle = '#eee'; x.fillRect(20, 20, 24, 6); }) }),
    plastic: S({ color: 0x2a2c30, roughness: .55 }),
    white: S({ color: 0xf0efec, roughness: .45 }),
    leather: S({ color: 0x1c1c1e, roughness: .5, bumpMap: lb, bumpScale: .6 }),
    accent: S({ color: 0xd9281e, roughness: .4 }),
    accentLeather: S({ color: 0xd9281e, roughness: .48, bumpMap: lb, bumpScale: .6 }),
    red: S({ color: 0xb3201a, roughness: .55 }), blue: S({ color: 0x1b47a6, roughness: .55 }),
    yellow: S({ color: 0xe0ac12, roughness: .55 }), green: S({ color: 0x1f7a3f, roughness: .55 }),
    wood: S({ map: texRep('wood', .6), roughness: .55 }),
    plaster: S({ map: texRep('plaster', .4), roughness: .92 }),
    tile: S({ map: texRep('tile', .8), roughness: .22 }),
    concrete: S({ map: texRep('concrete', .5), roughness: .85 }),
    brick: S({ map: texRep('brick', .5), roughness: .9, bumpMap: texRep('brick', .5), bumpScale: 1.2 }),
    glass: S({ color: 0xcfe3e6, metalness: .1, roughness: .04, transparent: true, opacity: .2, depthWrite: false, side: THREE.DoubleSide, envMapIntensity: 1.6 }),
    mirror: S({ color: 0xdfe6e8, metalness: 1, roughness: .02, envMapIntensity: 1.25 }),
    leaf: S({ color: 0x2f6b34, roughness: .55, side: THREE.DoubleSide }), leaf2: S({ color: 0x4a8a3c, roughness: .55, side: THREE.DoubleSide }),
    soil: S({ color: 0x3a2a1e, roughness: 1 }), bark: S({ color: 0x5b4634, roughness: .95 }),
    water: S({ color: 0x9fd0ea, roughness: .05, transparent: true, opacity: .55 }),
    fabric: S({ color: 0x4c5259, roughness: .95 }), towel: S({ color: 0xe8e4da, roughness: 1 }),
    lightOn: new THREE.MeshStandardMaterial({ color: 0xffffff, emissive: 0xfff3dd, emissiveIntensity: 1.6 }),
    ledG: S({ color: 0x0b2, emissive: 0x1be05a, emissiveIntensity: 1.6 }),
    screen: S({ color: 0x050607, emissive: 0xffffff, emissiveMap: scCardio(), emissiveIntensity: .95, roughness: .2 }),
    tv: S({ color: 0x050607, emissive: 0xffffff, emissiveMap: scTV(), emissiveIntensity: .95, roughness: .2 }),
    code: S({ color: 0x050607, emissive: 0xffffff, emissiveMap: scCode(), emissiveIntensity: .95, roughness: .2 }),
    ghostOk: new THREE.MeshBasicMaterial({ color: 0x37c46b, transparent: true, opacity: .35, depthWrite: false }),
    ghostBad: new THREE.MeshBasicMaterial({ color: 0xe03a2f, transparent: true, opacity: .4, depthWrite: false }),
  });
  for (const k in M) M[k].name = k;
}
export function setAccent(c) { M.accent.color.set(c); M.accentLeather.color.set(c); }

const V = a => new THREE.Vector3(...a), UP = new THREE.Vector3(0, 1, 0);
const KEEPUV = new Set(['screen', 'tv', 'code']);
/** Zbiera kształty, scala je po materiale; "part" = ruchoma część z własnym pivotem. */
export class Kit {
  constructor() { this.parts = {}; this.part('root'); }
  part(n, pivot = [0, 0, 0]) { this.cur = this.parts[n] ||= { pivot, mats: {} }; return this; }
  add(mat, g, m4) {
    if (g.index) g = g.toNonIndexed();
    for (const k of Object.keys(g.attributes)) if (!['position', 'normal', 'uv'].includes(k)) g.deleteAttribute(k);
    g.clearGroups();
    if (m4) g.applyMatrix4(m4);
    const [a, b, c] = this.cur.pivot; g.translate(-a, -b, -c);
    if (!KEEPUV.has(mat)) { // mapowanie pudełkowe w metrach
      const p = g.attributes.position, n = g.attributes.normal, u = g.attributes.uv;
      for (let i = 0; i < p.count; i++) {
        const nx = Math.abs(n.getX(i)), ny = Math.abs(n.getY(i)), nz = Math.abs(n.getZ(i));
        if (ny >= nx && ny >= nz) u.setXY(i, p.getX(i), p.getZ(i)); else if (nx > nz) u.setXY(i, p.getZ(i), p.getY(i)); else u.setXY(i, p.getX(i), p.getY(i));
      }
    }
    (this.cur.mats[mat] ||= []).push(g); return this;
  }
  box(mat, w, h, d, x, y, z, o = {}) {
    const m = new THREE.Matrix4().compose(V([x, y, z]), new THREE.Quaternion().setFromEuler(new THREE.Euler(o.rx || 0, o.ry || 0, o.rz || 0)), V([1, 1, 1]));
    const r = Math.min(o.r ?? .012, w / 2 - .0005, h / 2 - .0005, d / 2 - .0005);
    return this.add(mat, r < .002 ? new THREE.BoxGeometry(w, h, d) : new RoundedBoxGeometry(w, h, d, r > .03 ? 3 : 1, r), m);
  }
  beam(mat, a, b, w = .06, d = w, r = .008) {
    const A = V(a), B = V(b), dir = B.clone().sub(A), L = dir.length(); dir.normalize();
    let X = new THREE.Vector3(1, 0, 0); if (Math.abs(dir.x) > .9) X.set(0, 0, 1);
    const Z = new THREE.Vector3().crossVectors(X, dir).normalize(); X.crossVectors(dir, Z);
    return this.add(mat, new RoundedBoxGeometry(w, L, d, 1, r), new THREE.Matrix4().makeBasis(X, dir, Z).setPosition(A.add(B).multiplyScalar(.5)));
  }
  cyl(mat, a, b, r, r2 = r, seg = 20) {
    const A = V(a), B = V(b), dir = B.clone().sub(A), L = dir.length();
    const q = new THREE.Quaternion().setFromUnitVectors(UP, dir.normalize());
    return this.add(mat, new THREE.CylinderGeometry(r2, r, L, seg), new THREE.Matrix4().compose(A.add(B).multiplyScalar(.5), q, V([1, 1, 1])));
  }
  tube(mat, pts, r = .016, seg = 28, tension = .35) {
    return this.add(mat, new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts.map(V), false, 'catmullrom', tension), seg, r, 10));
  }
  lathe(mat, prof, pos, axis = [0, 1, 0], seg = 36) {
    const q = new THREE.Quaternion().setFromUnitVectors(UP, V(axis).normalize());
    return this.add(mat, new THREE.LatheGeometry(prof.map(p => new THREE.Vector2(p[0], p[1])), seg), new THREE.Matrix4().compose(V(pos), q, V([1, 1, 1])));
  }
  ball(mat, r, x, y, z, s = [1, 1, 1], o = {}) {
    return this.add(mat, new THREE.SphereGeometry(r, 18, 12), new THREE.Matrix4().compose(V([x, y, z]), new THREE.Quaternion().setFromEuler(new THREE.Euler(o.rx || 0, o.ry || 0, o.rz || 0)), V(s)));
  }
  quad(mat, w, h, x, y, z, rx = 0, ry = 0) {
    const m = new THREE.Matrix4().makeRotationFromEuler(new THREE.Euler(rx, ry, 0, 'YXZ')).setPosition(x, y, z);
    return this.add(mat, new THREE.PlaneGeometry(w, h), m);
  }
  /** talerz olimpijski na osi X */
  plate(mat, x, y, z, R = .225, t = .045) {
    const h = t / 2;
    this.lathe(mat, [[.026, -h], [.06, -h], [.062, -h * .55], [R * .74, -h * .5], [R * .8, -h], [R - .006, -h], [R, -h + .006], [R, h - .006], [R - .006, h], [R * .8, h], [R * .74, h * .5], [.062, h * .55], [.06, h], [.026, h]], [x, y, z], [1, 0, 0]);
    return this.cyl('chrome', [x - h - .001, y, z], [x + h + .001, y, z], .036, .036, 18);
  }
  barbell(y, z, plates = [['red', .225], ['yellow', .2]], half = 1.0) {
    this.cyl('chrome', [-half * .66, y, z], [half * .66, y, z], .014, .014, 12);
    for (const s of [-1, 1]) {
      this.cyl('silver', [s * half * .66, y, z], [s * half, y, z], .025, .025, 14).cyl('chrome', [s * half * .65, y, z], [s * half * .67, y, z], .036);
      let x = half * .7; for (const [m, R] of plates) { this.plate(m, s * x, y, z, R); x += .05; }
      this.cyl('black', [s * (x - .02), y, z], [s * (x + .02), y, z], .036);
    }
    return this;
  }
  dumbbell(x, y, z, r = .06, L = .13, ax = [1, 0, 0]) {
    const p = t => [x + ax[0] * t, y + ax[1] * t, z + ax[2] * t];
    this.cyl('chrome', p(-L / 2), p(L / 2), .015, .015, 10);
    for (const s of [-1, 1]) this.cyl('rubber', p(s * L / 2), p(s * (L / 2 + r * .95)), r, r, 8).cyl('silver', p(s * (L / 2 + r * .95)), p(s * (L / 2 + r * .95 + .002)), r * .62, r * .62, 16);
    return this;
  }
  done() {
    const out = {};
    for (const [n, p] of Object.entries(this.parts)) out[n] = { pivot: p.pivot, meshes: Object.entries(p.mats).map(([m, gs]) => ({ m, g: mergeGeometries(gs) })) };
    return out;
  }
}
const NOSHADOW = new Set(['glass', 'screen', 'tv', 'code', 'lightOn', 'ledG', 'water']);
export function instantiate(tpl) {
  const root = new THREE.Group(); root.parts = {};
  for (const [n, p] of Object.entries(tpl)) {
    const g = n === 'root' ? root : new THREE.Group();
    if (n !== 'root') { g.position.set(...p.pivot); g.rest = [...p.pivot]; root.add(g); root.parts[n] = g; }
    for (const { m, g: geo } of p.meshes) { const me = new THREE.Mesh(geo, M[m]); me.castShadow = !NOSHADOW.has(m); me.receiveShadow = true; g.add(me); }
  }
  return root;
}

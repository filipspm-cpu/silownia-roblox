// Logika gry: stan, budowanie, nawigacja, klienci, pracownicy, ekonomia.
import * as THREE from 'three';
import { Kit, instantiate, M, setAccent } from './kit.js';
import { ITEMS, BYID, TRAIN, poses, blocks } from './items.js';
import { Person, P } from './human.js';
import { HALLS, FLOORS } from './world.js';

const { min, max, floor, random, hypot, sin, cos, PI, atan2, abs, round } = Math;
const pick = a => a[random() * a.length | 0], clamp = (v, a, b) => min(b, max(a, v));
export const zl = n => round(n).toLocaleString('pl-PL') + ' zł';
export const pl = (n, a, b, c) => { const d = n % 10, h = n % 100; return n + ' ' + (n === 1 ? a : d > 1 && d < 5 && (h < 12 || h > 14) ? b : c); };

export const ROLES = {
  recepcjonista: { n: 'Recepcja', pay: 130, d: 'Szybko obsługuje klientów przy wejściu.' },
  sprzatacz: { n: 'Sprzątanie', pay: 100, d: 'Usuwa brud z podłogi.' },
  serwisant: { n: 'Serwis', pay: 140, d: 'Naprawia i konserwuje sprzęt.' },
  trener: { n: 'Trener', pay: 170, d: 'Pomaga ćwiczącym i sprzedaje treningi personalne.' },
  programista: { n: 'Programista', pay: 210, d: 'Pisze Twoje aplikacje. Potrzebuje biurka.' },
};
export const FEATS = {
  qr: { n: 'Karnet w telefonie', c: 900, p: 20, d: 'Szybsze wejście, łatwiej kupić karnet' }, plany: { n: 'Plany treningowe', c: 1200, p: 25, d: 'Klienci są bardziej zadowoleni' },
  rez: { n: 'Rezerwacja sprzętu', c: 1400, p: 30, d: 'Mniej złości w kolejkach' }, push: { n: 'Powiadomienia', c: 600, p: 15, d: 'Więcej klientów co dzień' },
  wyzwania: { n: 'Wyzwania i ranking', c: 1300, p: 30, d: 'Mniej osób rezygnuje z karnetu' }, dieta: { n: 'Dieta i kalorie', c: 1600, p: 35, d: 'Przychód z abonamentu premium' }, sklep: { n: 'Sklep', c: 2200, p: 40, d: 'Przychód ze sprzedaży odżywek' },
};
export const SECTIONS = { cennik: 'Cennik', opinie: 'Opinie klientów', zespol: 'Zespół', sprzet: 'Lista sprzętu', godziny: 'Godziny otwarcia', zapisy: 'Kup karnet online' };
export const GOALS = [
  ['Postaw wejście w ścianie frontowej', s => s.has('wejscie'), 500, 'baza'], ['Postaw recepcję', s => s.has('recepcja'), 500, 'baza'], ['Postaw bramki wejściowe', s => s.has('bramki'), 500, 'baza'], ['Zbuduj szatnię', s => s.has('szatnia'), 800, 'baza'],
  ['Kup 3 sprzęty do ćwiczeń', s => s.trainCount() >= 3, 800, 'cardio'], ['Zatrudnij osobę na recepcję', s => s.S.staff.some(e => e.role === 'recepcjonista'), 400, '#kadry'], ['Otwórz siłownię', s => s.S.open, 1000, '#open'],
  ['Odpowiedz na opinię klienta', s => s.S.replied > 0, 600, '#opinie'], ['Opublikuj stronę internetową', s => s.S.site.pub, 1200, '#strona'], ['Zbuduj prysznice', s => s.has('lazienka'), 1000, 'baza'],
  ['Zatrudnij programistę i daj mu biurko', s => s.has('biurko') && s.S.staff.some(e => e.role === 'programista'), 1200, '#kadry'], ['Wypuść własną aplikację', s => s.S.apps.some(a => a.rel), 3000, '#aplikacje'],
  ['Sprzedaj 25 karnetów', s => s.S.members >= 25, 2500, '#finanse'], ['Osiągnij ocenę 4,5', s => s.S.rating >= 4.5 && s.S.reviews.length >= 10, 4000, '#opinie'], ['Powiększ halę', s => s.S.level > 0, 5000, '#lokal'], ['Miej 100 karnetów', s => s.S.members >= 100, 15000, '#finanse'],
];
const NM = ['Adam', 'Bartek', 'Kuba', 'Marek', 'Paweł', 'Tomek', 'Michał', 'Kamil', 'Damian', 'Łukasz', 'Oskar', 'Igor', 'Wojtek', 'Rafał'], NF = ['Ania', 'Kasia', 'Ola', 'Magda', 'Julia', 'Zosia', 'Natalia', 'Ewa', 'Monika', 'Karolina', 'Iga', 'Marta', 'Paulina', 'Weronika'], SN = 'ABCDGJKLMNPRSTWZ';
export const newName = sex => pick(sex === 'f' ? NF : NM) + ' ' + pick([...SN]) + '.';

// Co klient może zapamiętać: [tekst do opinii (lista), "myśl"]
const T = {
  brakObslugi: ['Na recepcji nikogo, sam musiałem się obsłużyć.|Recepcja pusta, szkoda czasu na czekanie.', 'Halo, jest tu ktoś?'],
  kolejkaRec: ['Długa kolejka przy recepcji.|Stałem w kolejce do wejścia dłużej niż ćwiczyłem.', 'Ale kolejka…'], szybko: ['Miła i sprawna obsługa na wejściu.|Recepcja na medal, wszystko załatwione w chwilę.', 'Szybko poszło!'],
  drogo: ['Za drogo jak na to, co tu jest.|Cena wejścia przesadzona.', 'Trochę drogo.'], tanio: ['Świetna cena!|Za te pieniądze nie ma lepszego miejsca.', 'Dobra cena.'],
  tlokSzatnia: ['W szatni nie ma gdzie usiąść.|Za mała szatnia, ścisk.', 'Szatnia pełna.'], zajete: ['Wszystko zajęte, za mało sprzętu.|Pół treningu czekałem na wolne miejsce.', 'Wszystko zajęte…'],
  zepsute: ['Zepsuty sprzęt stoi i nikt go nie naprawia.|Kolejny raz trafiłem na awarię.', 'Znowu nie działa!'], brakSprzetu: ['Brakuje mi tu kilku maszyn: %.|Przydałoby się więcej sprzętu, np. %.', 'Szkoda, że nie ma tu więcej sprzętu.'],
  trening: ['Porządny sprzęt, dobry trening.|Super się tu ćwiczy.|% na plus, chodzi jak nowy.', 'Dobry trening!'], brudno: ['Brudno. Ktoś powinien tu posprzątać.|Lepiąca się podłoga, fuj.', 'Tu dawno nikt nie sprzątał.'], czysto: ['Bardzo czysto.|Czyściutko, aż miło.', 'Ale czysto.'],
  trener: ['Trener poprawił mi technikę, polecam!|Świetny trener, widać że zna się na rzeczy.', 'Trener naprawdę pomógł.'], prysznic: ['Prysznice czyste i ciepłe.|Po treningu porządny prysznic, tak ma być.', 'Prysznic był super.'], brakPrysznica: ['Brak pryszniców to jakiś żart.|Musiałem wracać spocony do domu, nie ma prysznica.', 'Nie ma gdzie się umyć?'],
  woda: ['Darmowa woda, duży plus.', 'Woda gratis, fajnie.'], bar: ['Pyszny szejk po treningu.|Bar proteinowy to świetny pomysł.', 'Mmm, szejk.'], ladnie: ['Bardzo ładne wnętrze.|Klimat miejsca na piątkę.', 'Ładnie tu.'], pusto: ['Smutne, puste wnętrze.|Przydałoby się trochę roślin i luster.', 'Pusto tu jakoś.'], app: ['Aplikacja siłowni bardzo wygodna.|Apka ogarnia wszystko, polecam.', 'Fajna ta apka.'], appBug: ['Aplikacja ciągle się wiesza.|Apka wyrzuca mnie po zalogowaniu.', 'Apka znowu padła.'], tlok: ['Straszny tłok.', 'Ale tłok.'],
};

/* ---------- nawigacja ---------- */
const NX = 68, NZ = 58, OX = -17, OZ = -21.5, CELL = .5;
const ci = (x, z) => { const i = floor((x - OX) / CELL), j = floor((z - OZ) / CELL); return i < 0 || j < 0 || i >= NX || j >= NZ ? -1 : i + j * NX; };
const cx = c => OX + (c % NX + .5) * CELL, cz = c => OZ + (floor(c / NX) + .5) * CELL;

export class Sim {
  constructor(world, tpl, ui) {
    this.w = world; this.tpl = tpl; this.ui = ui; this.items = []; this.people = []; this.spots = []; this.t = 0; this.speed = 1; this.group = new THREE.Group(); world.s.add(this.group); this.nav = new Uint8Array(NX * NZ); this.pops = [];
    const sk = new THREE.CircleGeometry(.24, 20); this.spotGeo = sk; this.spotMat = new THREE.MeshStandardMaterial({ color: '#6d5f45', transparent: true, opacity: .5, roughness: .15, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2 });
    const mk = new Kit(); mk.cyl('wood', [0, 0, 0], [0, 1.4, 0], .013).box('towel', .34, .06, .12, 0, .02, 0, { r: .025 }); this.mop = mk.done();
  }
  static fresh(name, color) { return { v: 1, name, color, money: 45000, day: 1, min: 480, level: 0, floor: 'rubber', items: [], staff: [], price: 35, pass: 89, members: 0, renew: 0, reviews: [], rating: 3.5, apps: [], site: { pub: false, tpl: 0, head: 'Trenuj po swojemu', desc: 'Nowa siłownia w Twojej okolicy. Wpadnij na pierwszy trening.', sec: { cennik: true }, photo: '', visits: 0, color }, hist: [], goal: 0, open: false, replied: 0, loan: 0, uid: 1, today: {}, ads: 0, visitors: 0, unread: 0, cand: null }; }
  load(S) {
    for (const a of [...this.people]) this.remove(a); for (const i of [...this.items]) this.group.remove(i.obj); this.items = []; this.clearSpots(); this.S = S; setAccent(S.color); this.door = null;
    for (const d of S.items) this.spawnItem(d); this.rebuildHall(); this.spawnStaff(); if (!S.cand) this.newCandidates(); this.w.daylight(S.min);
  }
  /* --- pieniądze --- */
  earn(k, v, at) { this.S.money += v; this.S.today[k] = (this.S.today[k] || 0) + v; if (at) this.pops.push({ x: at.x, y: 2, z: at.z, t: '+' + zl(v), age: 0 }); this.ui.money(v); }
  spend(k, v) { if (this.S.money < v) { this.ui.toast('Za mało pieniędzy. Potrzebujesz ' + zl(v) + '.', 'bad'); return false; } this.S.money -= v; this.S.today[k] = (this.S.today[k] || 0) - v; this.ui.money(-v); return true; }
  has(id) { return this.items.some(i => i.id === id); } trainCount() { return this.items.filter(i => TRAIN.includes(i.def)).length; }
  /* --- obiekty --- */
  spawnItem(d) { const def = BYID[d.id], obj = instantiate(this.tpl[d.id]); obj.position.set(d.x, 0, d.z); obj.rotation.y = d.r * PI / 2; this.group.add(obj); const it = Object.assign(d, { }); const o = { id: d.id, def, data: it, obj, busy: null, q: [], inside: 0, spots: [] }; obj.item = o; if (obj.parts.belt) { obj.parts.belt.children[0].material = M.belt.clone(); obj.parts.belt.children[0].material.map = M.belt.map.clone(); } this.items.push(o); if (d.id === 'wejscie') this.door = o; this.idle(o); return o; }
  idle(o) { const q = o.obj.parts; for (const n in q) { q[n].position.set(...q[n].rest); q[n].rotation.set(0, 0, 0); } // spoczynek
    if (q.dL) q.dL.visible = q.dR.visible = false; if (o.id === 'wioslarz') { q.seat.position.z = -.15; q.handle.position.set(0, .62, .5); q.cable.visible = false; } if (o.id === 'wyciag') { q.bar.position.set(0, 1.95, .04); q.cable.position.set(0, 2.0, .04); q.cable.scale.y = .26; } if (o.id === 'brama') for (const [n, s] of [['L', 1], ['R', -1]]) { q['h' + n].position.set(s * 1.08, 1.75, 0); q['c' + n].position.set(s * 1.1, 1.75, 0); q['c' + n].scale.y = .2; q['c' + n].quaternion.identity(); } if (o.id === 'orbitrek') { q.pedL.position.set(0, .38, .1); q.pedR.position.set(0, .28, -.1); } }
  rect(d) { const f = BYID[d.id], s = d.r % 2, w = s ? f.d : f.w, h = s ? f.w : f.d; return [d.x - w / 2, d.z - h / 2, d.x + w / 2, d.z + h / 2]; }
  loc(d, x, z) { const a = d.r * PI / 2; return { x: d.x + x * cos(a) + z * sin(a), z: d.z - x * sin(a) + z * cos(a) }; }
  /** zwraca '' gdy można postawić, inaczej powód */
  check(d, ignore) {
    const f = BYID[d.id], { w, d: D } = HALLS[this.S.level], e = .01;
    if (f.wall) { if (abs(d.x) > w / 2 - 1.4) return 'Za blisko rogu'; const c = ci(d.x, -.4); for (const o of this.items) if (o !== ignore && !o.def.wall) { const [a, , b, z2] = this.rect(o.data); if (z2 > -1 && b > d.x - 1 && a < d.x + 1) return 'Coś zasłania wejście'; } return ''; }
    const [a, b, c, g] = this.rect(d); if (a < -w / 2 - e || c > w / 2 + e || b < -D - e || g > e) return 'Poza halą';
    if (this.door && this.door !== ignore && g > -1.05 && c > this.door.data.x - 1 && a < this.door.data.x + 1) return 'Zasłania wejście';
    for (const o of this.items) if (o !== ignore && !o.def.wall) { const r = this.rect(o.data); if (a < r[2] - e && c > r[0] + e && b < r[3] - e && g > r[1] + e) return 'Miejsce zajęte'; }
    const nav = this.makeNav([...this.items.filter(o => o !== ignore).map(o => o.data), d]); const st = this.door ? ci(this.door.data.x, -.6) : -1; const reach = st >= 0 ? this.flood(nav, st) : null;
    for (const o of [...this.items.filter(o => o !== ignore).map(o => o.data), d]) for (const p of this.access(o)) { const k = ci(p.x, p.z); if (k < 0 || nav[k] === 1 || (reach && !reach[k])) return o === d ? 'Brak dojścia' : 'Blokuje dojście: ' + BYID[o.id].name; }
    return '';
  }
  access(d) { const f = BYID[d.id]; if (d.id === 'bramki') return [this.loc(d, .5, 1), this.loc(d, .5, -1)]; if (f.room) return [this.loc(d, .25, f.d / 2 + .3)]; if (d.id === 'biurko') return [this.loc(d, 0, -1)]; return (f.use || []).map(u => this.loc(d, ...u.acc)); }
  makeNav(list) { // 1 = ściana, 2 = bramka
    const n = new Uint8Array(NX * NZ), { w, d } = HALLS[this.S.level], dx = list.find(o => o.id === 'wejscie')?.x;
    for (let c = 0; c < n.length; c++) { const x = cx(c), z = cz(c); if (z > 4.6) n[c] = 1; else if (z < 0) { if (x < -w / 2 || x > w / 2 || z < -d) n[c] = 1; } else if (z < .5 && !(dx != null && abs(x - dx) < .8)) n[c] = 1; }
    for (const o of list) { const f = BYID[o.id]; if (f.wall) continue; const [a, b, c, g] = this.rect(o); for (let x = a + .25; x < c; x += .5) for (let z = b + .25; z < g; z += .5) { const t = -o.r * PI / 2, X = x - o.x, Z = z - o.z, lx = X * cos(t) + Z * sin(t), lz = -X * sin(t) + Z * cos(t), k = ci(x, z); if (k >= 0 && blocks(f, lx, lz)) n[k] = o.id === 'bramki' ? 2 : 1; } }
    return n;
  }
  flood(n, s) { const seen = new Uint8Array(n.length), q = [s]; seen[s] = 1; while (q.length) { const c = q.pop(), i = c % NX; for (const k of [i > 0 ? c - 1 : -1, i < NX - 1 ? c + 1 : -1, c - NX, c + NX]) if (k >= 0 && k < n.length && !seen[k] && n[k] !== 1) { seen[k] = 1; q.push(k); } } return seen; }
  refresh() { this.nav = this.makeNav(this.items.map(o => o.data)); }
  rebuildHall() { const S = this.S; this.w.buildHall(S.level, S.floor, this.door ? this.door.data.x : null, S.name, S.color); this.refresh(); }
  place(d, free) { const f = BYID[d.id]; if (!free && !this.spend('sprzęt', f.price)) return null; d.uid = this.S.uid++; d.wear = 0; d.broken = false; this.S.items.push(d); const o = this.spawnItem(d); f.wall ? this.rebuildHall() : this.refresh(); this.spawnStaff(); return o; }
  sell(o) { const v = round(o.def.price * (o.data.broken ? .3 : .6)); this.earn('sprzedaż sprzętu', v); this.drop(o); this.ui.toast(`Sprzedano: ${o.def.name}, ${zl(v)}.`); }
  drop(o) { this.group.remove(o.obj); this.items.splice(this.items.indexOf(o), 1); this.S.items.splice(this.S.items.indexOf(o.data), 1); if (o === this.door) { this.door = null; this.S.open = false; this.rebuildHall(); } else this.refresh(); }
  solidAt(x, z) { const c = ci(x, z); return c >= 0 && this.nav[c] !== 1; }
  inUse(o) { return o.busy || o.inside > 0 || o.q.length > 0; }
  /* --- ścieżki --- */
  free(x, z) { let c = ci(x, z); if (c >= 0 && this.nav[c] !== 1) return c; let best = -1, bd = 9; for (let r = 1; r < 6; r++) { for (let a = -r; a <= r; a++) for (let b = -r; b <= r; b++) { const k = ci(x + a * CELL, z + b * CELL); if (k >= 0 && this.nav[k] !== 1) { const d = hypot(a, b); if (d < bd) { bd = d; best = k; } } } if (best >= 0) return best; } return -1; }
  path(x0, z0, x1, z1, gates) {
    const n = this.nav, s = this.free(x0, z0), g = this.free(x1, z1); if (s < 0 || g < 0) return null; const G = this._g ||= new Float32Array(NX * NZ), F = this._f ||= new Int32Array(NX * NZ); G.fill(1e9); F.fill(-1); const ok = c => n[c] === 0 || (gates && n[c] === 2) || c === s || c === g;
    const hp = [[0, s]], gx = g % NX, gz = floor(g / NX), h = c => { const a = abs(c % NX - gx), b = abs(floor(c / NX) - gz); return max(a, b) + .414 * min(a, b); }; G[s] = 0;
    const push = e => { let i = hp.push(e) - 1; while (i) { const p = i - 1 >> 1; if (hp[p][0] <= e[0]) break; hp[i] = hp[p]; i = p; } hp[i] = e; }; const pop = () => { const t = hp[0], e = hp.pop(); if (hp.length) { let i = 0; for (;;) { let c = i * 2 + 1; if (c >= hp.length) break; if (c + 1 < hp.length && hp[c + 1][0] < hp[c][0]) c++; if (hp[c][0] >= e[0]) break; hp[i] = hp[c]; i = c; } hp[i] = e; } return t; };
    while (hp.length) { const [, c] = pop(); if (c === g) break; const i = c % NX, j = floor(c / NX); for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) { if (!a && !b) continue; const x = i + a, z = j + b; if (x < 0 || z < 0 || x >= NX || z >= NZ) continue; const k = x + z * NX; if (!ok(k) || (a && b && (!ok(i + a + j * NX) || !ok(i + (j + b) * NX)))) continue; const near = (x > 0 && n[k - 1]) || (x < NX - 1 && n[k + 1]) || n[k - NX] || n[k + NX] ? .35 : 0, v = G[c] + (a && b ? 1.414 : 1) + near; if (v < G[k]) { G[k] = v; F[k] = c; push([v + h(k), k]); } } }
    if (F[g] < 0 && g !== s) return null; let p = []; for (let c = g; c >= 0 && c !== s; c = F[c]) p.push([cx(c), cz(c)]); p.reverse(); const cl = (a, b) => { const L = hypot(b[0] - a[0], b[1] - a[1]), m = Math.ceil(L / .15); for (let i = 0; i <= m; i++) { const x = a[0] + (b[0] - a[0]) * i / m, z = a[1] + (b[1] - a[1]) * i / m; for (const [e, f] of [[.17, .17], [-.17, .17], [.17, -.17], [-.17, -.17]]) { const c = ci(x + e, z + f); if (c < 0 || !ok(c)) return false; } } return true; };
    const out = []; let cur = [x0, z0], i = 0; while (i < p.length) { let j = p.length - 1; while (j > i && !cl(cur, p[j])) j--; out.push(p[j]); cur = p[j]; i = j + 1; } return out;
  }
  /* --- postacie --- */
  spawn(o, x, z) { const p = new Person(o); p.obj.position.set(x, 0, z); this.w.s.add(p.obj); const a = { p, x, z, ry: 0, ph: random() * 6, pose: 'stoi', part: null, tt: random() * 9, v: 1.25 + random() * .25, name: newName(p.sex), sat: 60, notes: [], kind: 'client', think: '' }; this.people.push(a); return a; }
  remove(a) { a.p.dispose(); this.w.s.remove(a.p.obj); const i = this.people.indexOf(a); if (i >= 0) this.people.splice(i, 1); this.release(a); if (a.mop) a.p.obj.remove(a.mop); }
  release(a) { if (a.using) { a.using.busy = null; this.idle(a.using); a.using = null; } if (a.room) { a.room.inside--; if (a.spot != null) a.room.spots[a.spot] = 0; a.room = null; } for (const o of this.items) { const i = o.q.indexOf(a); if (i >= 0) o.q.splice(i, 1); } }
  setPose(a, n, d) { if (a.pose !== n) { a.pose = n; a.p.cut(d || .35); } }
  note(a, k, d, arg) { const e = a.notes.find(n => n.k === k); if (e) { a.sat += d * .35; e.d += d * .35; } else { a.notes.push({ k, d, arg }); a.sat += d; } a.sat = clamp(a.sat, 0, 100); a.think = T[k][1]; a.thinkT = 5; }
  *walk(a, x, z, ry) {
    let pt = this.path(a.x, a.z, x, z, false) || this.path(a.x, a.z, x, z, true); if (!pt) { a.x = x; a.z = z; return; }
    if (pt.length) { const l = pt[pt.length - 1]; if (hypot(l[0] - x, l[1] - z) < .5 && this.nav[ci(x, z)] !== 1) pt[pt.length - 1] = [x, z]; }
    yield* this.follow(a, pt, ry);
  }
  *follow(a, pt, ry) {
    this.setPose(a, 'walk');
    for (const [x, z] of pt) for (;;) { const dt = yield, dx = x - a.x, dz = z - a.z, L = hypot(dx, dz), st = a.v * dt; if (L <= st || L < .01) { a.x = x; a.z = z; break; } a.x += dx / L * st; a.z += dz / L * st; a.ph += st / .3; this.turn(a, atan2(dx, dz), dt); }
    this.setPose(a, 'stoi'); if (ry != null) yield* this.wait(a, .25, ry);
  }
  turn(a, r, dt) { let d = (r - a.ry) % (2 * PI); if (d > PI) d -= 2 * PI; if (d < -PI) d += 2 * PI; a.ry += d * min(1, dt * 9); }
  *wait(a, s, ry) { while (s > 0) { const dt = yield; s -= dt; if (ry != null) this.turn(a, ry, dt); } }
  *slide(a, x, z, ry, s = .6) { const X = a.x, Z = a.z; let t = 0; while (t < s) { t += yield; const k = min(1, t / s), e = k * k * (3 - 2 * k); a.x = X + (x - X) * e; a.z = Z + (z - Z) * e; if (ry != null) this.turn(a, ry, .05); } if (ry != null) a.ry = ry; }
  *use(a, o, u, dur) { // rezerwacja musi już być zrobiona
    const d = o.data, A = this.loc(d, ...u.acc), at = u.at ? this.loc(d, ...u.at) : { x: d.x, z: d.z }, ry = d.r * PI / 2 + (u.ry || 0); yield* this.walk(a, A.x, A.z); a.part = o.obj.parts; a.local = !u.at; const hide = o.obj.parts; if (hide.dL) hide.dL.visible = hide.dR.visible = true; if (hide.cable) hide.cable.visible = true;
    a.tt = 0; this.setPose(a, u.pose, .6); a.on = o; yield* this.slide(a, at.x, at.z, ry); yield* this.wait(a, dur, ry); a.on = null; a.part = null; a.local = false; o.busy = null; a.using = null; this.idle(o); this.setPose(a, 'walk', .5); yield* this.slide(a, A.x, A.z, null, .5);
  }
  app(f) { return this.S.apps.some(a => a.rel && a.feats[f] >= 1); }
  appBugs() { const r = this.S.apps.filter(a => a.rel); return r.length ? r.reduce((s, a) => s + a.bugs, 0) / r.length : 0; }
  decor() { return min(9, this.items.reduce((s, o) => s + (o.data.broken ? 0 : o.def.sat), 0) * 16 / (12 + this.S.level * 8)); }
  clean() { return clamp(100 - this.spots.length * 5.5, 0, 100); }
  value() { const v = new Set(this.items.filter(o => TRAIN.includes(o.def)).map(o => o.id)).size; return 24 + v * 1.9 + this.decor() + (this.has('lazienka') ? 5 : 0) + (this.S.rating - 3) * 5; }
  *lane(a, g) { const sd = this.door ? this.door.data : { x: 0, z: 0 }, L = random() < .5 ? .5 : -.5, A = this.loc(g.data, L, 1), B = this.loc(g.data, L, -1), dA = hypot(A.x - sd.x, A.z - sd.z), dB = hypot(B.x - sd.x, B.z - sd.z), io = dA < dB ? [A, B] : [B, A]; const [f, t] = a.in ? [io[1], io[0]] : io; yield* this.walk(a, f.x, f.z); if (!a.in) yield* this.wait(a, this.app('qr') ? .3 : .9, atan2(t.x - f.x, t.z - f.z)); a.x = f.x; a.z = f.z; yield* this.follow(a, [[t.x, t.z]]); a.in = !a.in; }
  *room(a, id, pose, dur, spots) {
    const rs = this.items.filter(o => o.id === id); if (!rs.length) return false; let o = rs.sort((p, q) => p.inside - q.inside)[0], w = 0; const cap = spots.length; while (o.inside >= cap) { if (w++ > 5) return null; this.setPose(a, 'stoi'); yield* this.wait(a, 2); }
    o.inside++; a.room = o; let i = 0; const st = floor(random() * cap); for (let k = 0; k < cap; k++) { i = (st + k) % cap; if (!o.spots[i]) break; } o.spots[i] = 1; a.spot = i; const [x, z, rr = 0, cx0, cz0] = spots[i], p = this.loc(o.data, x, z); const c = cx0 != null ? this.loc(o.data, cx0, cz0) : p; yield* this.walk(a, c.x, c.z); const ry = o.data.r * PI / 2 + rr; if (cx0 != null) yield* this.slide(a, p.x, p.z, ry); this.setPose(a, pose, .5); yield* this.wait(a, dur * .6, ry); a.mid?.(); yield* this.wait(a, dur * .4, ry); this.setPose(a, 'stoi'); if (cx0 != null) yield* this.slide(a, c.x, c.z); o.inside--; o.spots[i] = 0; a.room = null; a.spot = null; return true;
  }
  *client(a) {
    const S = this.S, D = this.door.data; a.want = pick(['cardio', 'sila', 'mix']); a.member = random() < S.members * .35 / (S.members * .35 + 24);
    yield* this.walk(a, D.x + (random() - .5), 1.4); if (!S.open) return void (yield* this.leave(a)); yield* this.walk(a, D.x, -.7);
    const gates = this.items.filter(o => o.id === 'bramki'); a.free = !gates.length && random() < .3;
    const desk = this.items.filter(o => o.id === 'recepcja').sort((p, q) => p.q.length - q.q.length)[0];
    if (desk && !a.free && !(a.member && this.app('qr'))) {
      desk.q.push(a); let w = 0, pos = -1; for (;;) { const i = desk.q.indexOf(a); if (i !== pos) { pos = i; const q = this.loc(desk.data, i ? .55 * (i % 2 ? 1 : -1) * .4 : 0, 1.25 + i * .75); yield* this.walk(a, q.x, q.z, desk.data.r * PI / 2 + PI); } if (!i) break; yield* this.wait(a, .5); w += .5; }
      if (w > 14) this.note(a, 'kolejkaRec', -9); const c = desk.clerk, ok = c && c.ready; yield* this.wait(a, ok ? 3.6 - c.emp.skill * .45 : 8, desk.data.r * PI / 2 + PI); if (ok) c.emp.skill > 2 && w < 8 && this.note(a, 'szybko', 5); else this.note(a, 'brakObslugi', -9);
      if (!a.member) { const v = this.value() + random() * 14 - 5; if (S.price > v * 1.35) { this.note(a, 'drogo', -32); desk.q.shift(); this.review(a, .8); return void (yield* this.leave(a)); } if (S.price > v) this.note(a, 'drogo', -(S.price - v) * .8); else if (S.price < v * .72) this.note(a, 'tanio', 7); this.earn('wejścia', S.price, a); }
      desk.q.shift();
    }
    S.visitors++; S.today.goscie = (S.today.goscie || 0) + 1; if (gates.length) yield* this.lane(a, pick(gates));
    const LK = [[-1.7, 0, -PI / 2], [1.7, 0, PI / 2], [-.8, -.95, PI], [0, -.95, PI], [.8, -.95, PI], [-1.6, -.75, PI], [1.6, .75, PI / 2], [-1.6, .75, -PI / 2]];
    a.mid = () => a.p.wear(a.p.gym); if ((yield* this.room(a, 'szatnia', 'szafka', 5, LK)) !== true) { this.note(a, 'tlokSzatnia', -9); a.p.wear(a.p.gym); } a.mid = null;
    const n = 3 + floor(random() * 3), done = new Set(); let miss = 0; if (this.app('plany')) this.note(a, 'app', 5); if (this.appBugs() > 3 && random() < .3) this.note(a, 'appBug', -6);
    for (let i = 0; i < n; i++) {
      const pool = this.items.filter(o => TRAIN.includes(o.def) && !done.has(o.id)); let all = pool.filter(o => a.want === 'mix' || o.def.cat === a.want || random() < .2); if (!all.length) all = pool; if (!all.length) { miss++; if (done.size < 3 && miss === 1) this.note(a, 'brakSprzetu', -9, pick(ITEMS.filter(t => TRAIN.includes(t) && !this.has(t.id)))?.name.toLowerCase() || 'więcej maszyn'); done.clear(); continue; }
      let o = null, tr = 0; while (!o && tr < 3) { const f = all.filter(o => !o.busy && !o.data.broken && this.items.includes(o)); if (f.length) { o = pick(f); break; } if (all.every(o => o.data.broken)) { this.note(a, 'zepsute', -11); break; } tr++; if (tr === 1) { const q = pick(all); const A = this.loc(q.data, ...q.def.use[0].acc); yield* this.walk(a, A.x + random() - .5, A.z + random() - .5); } yield* this.wait(a, 4 + random() * 2); if (tr === 3) this.note(a, 'zajete', this.app('rez') ? -4 : -9); }
      if (!o) continue; o.busy = a; a.using = o; done.add(o.id); yield* this.use(a, o, o.def.use[0], 11 + random() * 9); o.data.wear = min(95, o.data.wear + (['mata', 'hantle'].includes(o.id) ? .15 : .5 + random() * .8)); if (o.data.wear > 45 && random() < (o.data.wear - 42) / 420) { o.data.broken = true; this.note(a, 'zepsute', -8); this.ui.toast(`Awaria: ${o.def.name}. Kliknij sprzęt, żeby naprawić.`, 'bad'); this.ui.sound('bad'); } else this.note(a, 'trening', i ? 9 : 8, o.def.name);
      if (random() < .34 && this.spots.length < 18) this.addSpot(a.x + random() - .5, a.z + random() - .5); const c = this.clean(); if (i === 1) { if (c < 62) this.note(a, 'brudno', -(70 - c) * .4); else if (c > 88) this.note(a, 'czysto', 5); const dc = this.decor(); if (dc > 4.5) this.note(a, 'ladnie', dc); else if (dc < 1.2 && random() < .4) this.note(a, 'pusto', -4); if (this.people.length > HALLS[S.level].w * HALLS[S.level].d / 8.5) this.note(a, 'tlok', -5); }
      if (random() < .3) { const w = this.items.filter(o => ['water', 'rest'].includes(o.def.use?.[0].kind) && !o.busy); if (w.length) { const q = pick(w), u = q.def.use[0]; q.busy = a; a.using = q; yield* this.use(a, q, u, 4); if (u.kind === 'water') this.note(a, 'woda', 4); } }
    }
    if (random() < .55) { const w = this.items.filter(o => o.def.use?.[0].kind === 'shop' && !o.busy); if (w.length) { const q = pick(w), u = q.def.use[0]; q.busy = a; a.using = q; yield* this.use(a, q, u, 5); this.earn('bar i automaty', u.gain, a); if (q.id === 'bar') this.note(a, 'bar', 5); } }
    if (random() < .6) { const r = yield* this.room(a, 'lazienka', 'prysznic', 6, [[-1.45, -.95, PI, -1.25, -.25], [-.45, -.95, PI, -.3, -.25], [1.3, -.4, PI]]); if (r) this.note(a, 'prysznic', 8); else if (r === false && random() < .6) this.note(a, 'brakPrysznica', -7); }
    a.mid = () => a.p.wear(a.p.street); if ((yield* this.room(a, 'szatnia', 'szafka', 4, LK)) !== true) a.p.wear(a.p.street); a.mid = null; if (gates.length && a.in) yield* this.lane(a, pick(gates.filter(g => this.items.includes(g))) || gates[0]);
    if (!a.member && !a.free && a.sat > 60 && random() < (a.sat - 35) / 100 * (this.app('qr') ? 1.35 : 1) * clamp(1.6 - S.pass / 160, .15, 1.3)) { S.members++; this.earn('karnety', S.pass, a); a.member = true; }
    this.review(a, .42); yield* this.leave(a);
  }
  *leave(a) { if (this.door && a.z < 0) { yield* this.walk(a, this.door.data.x, -.7); yield* this.walk(a, this.door.data.x, 1.3); } yield* this.walk(a, random() < .5 ? -15.8 : 15.8, 2 + random() * 2); }
  review(a, pr) {
    const S = this.S, st = clamp(round((a.sat - 14) / 16.5), 1, 5); const w = S.reviews.slice(0, 40); if (random() > pr) { S.rating += (clamp((a.sat - 14) / 16.5, 1, 5) - S.rating) * .008; return; }
    const good = st >= 4, ns = [...a.notes].sort((p, q) => good ? q.d - p.d : p.d - q.d).filter(n => good ? n.d > 0 : n.d < 0).slice(0, st === 3 ? 1 : 2), other = [...a.notes].sort((p, q) => good ? p.d - q.d : q.d - p.d)[0]; let tx = ns.map(n => pick(T[n.k][0].split('|')).replace('%', n.arg || 'sprzęt')); if (other && !ns.includes(other) && random() < .5 && (good ? other.d < 0 : other.d > 0)) tx.push((good ? 'Minus: ' : 'Plus: ') + pick(T[other.k][0].split('|')).replace('%', other.arg || 'sprzęt').replace(/^./, c => c.toLowerCase()));
    if (!tx.length) tx = [st > 3 ? 'W porządku miejsce, wrócę.' : 'Tak sobie. Bez szału.']; if (tx[0].startsWith('Musiałem') || a.p.sex === 'f') tx = tx.map(t => t.replace('Musiałem', 'Musiałam').replace('musiałem', 'musiałam').replace('sam ', 'sama ').replace('Stałem', 'Stałam').replace('czekałem', 'czekałam').replace('ćwiczyłem', 'ćwiczyłam').replace('trafiłem', 'trafiłam').replace('spocony', 'spocona'));
    const src = this.app('plany') && random() < .3 ? 'aplikacja' : S.site.pub && S.site.sec.opinie && random() < .35 ? 'strona' : 'mapa'; S.reviews.unshift({ id: S.uid++, n: a.name, st, tx: tx.join(' '), day: S.day, src, rep: 0, key: ns[0]?.k }); S.reviews.length = min(S.reviews.length, 80); S.unread = min(80, S.unread + 1); const r = S.reviews.slice(0, 30); S.rating = (r.reduce((s, x) => s + x.st, 0) + 3.5 * 3) / (r.length + 3); this.ui.review();
  }
  reply(r, kind) { if (r.rep) return; const S = this.S; if (kind === 2 && !this.spend('marketing', 60)) return; r.rep = kind; S.replied++; const p = [0, .3, .72][kind]; if (r.st < 4 && random() < p) { r.st = min(5, r.st + (kind === 2 ? 2 : 1)); r.up = 1; this.ui.toast(`${r.n} po Twojej odpowiedzi podnosi ocenę do ${r.st}.`, 'good'); } const q = S.reviews.slice(0, 30); S.rating = (q.reduce((s, x) => s + x.st, 0) + 10.5) / (q.length + 3); }
  addSpot(x, z) { const { w, d } = HALLS[this.S.level]; x = clamp(x, -w / 2 + .4, w / 2 - .4); z = clamp(z, -d + .4, -.4); const c = this.free(x, z); if (c < 0) return; const m = new THREE.Mesh(this.spotGeo, this.spotMat); m.rotation.x = -PI / 2; m.position.set(cx(c), .019, cz(c)); m.scale.set(.8 + random() * .7, .6 + random() * .5, 1); m.rotation.z = random() * 3; m.receiveShadow = true; m.spot = true; this.group.add(m); this.spots.push(m); }
  delSpot(m) { const i = this.spots.indexOf(m); if (i >= 0) { this.spots.splice(i, 1); this.group.remove(m); } } clearSpots() { for (const m of [...this.spots]) this.delSpot(m); }
  /* --- pracownicy --- */
  newCandidates() { this.S.cand = Object.keys(ROLES).flatMap(role => [0, 1].map(() => { const sex = random() < .5 ? 'f' : 'm', skill = 1 + floor(random() * 5); return { id: this.S.uid++, role, sex, skill, name: newName(sex), pay: round(ROLES[role].pay * (.62 + skill * .16) / 5) * 5, vi: sex === 'f' ? pick([3, 4]) : pick([0, 0, 1, 2]) }; })); }
  hire(c) { this.S.cand.splice(this.S.cand.indexOf(c), 1); this.S.staff.push(c); this.spawnStaff(); this.ui.toast(`${c.name} dołącza do zespołu.`, 'good'); } fire(e) { this.S.staff.splice(this.S.staff.indexOf(e), 1); const a = this.people.find(a => a.emp === e); if (a) this.remove(a); for (const o of this.items) if (o.clerk?.emp === e) o.clerk = null; }
  spawnStaff() { if (!this.door) return; for (const e of this.S.staff) if (!this.people.some(a => a.emp === e)) { const a = this.spawn({ sex: e.sex, vi: e.vi }, this.door.data.x + random() - .5, 1.6 + random()); a.emp = e; a.name = e.name; a.kind = 'staff'; a.p.wear({ ...a.p.gym, shirt: this.S.color, pants: '#1a1b1e', shoe: '#e9e9e6', tank: 0, sleeve: .17, stripe: 2, pant: e.role === 'programista' || e.role === 'recepcjonista' ? .1 : a.p.gym.pant, loose: .55, waist: .93 }); if (e.role === 'programista') a.p.wear({ ...a.p.street, shirt: '#2b2f36' }); a.gen = this.staff(a); a.gen.next(); } }
  *staff(a) {
    const r = a.emp.role; yield* this.wait(a, .1);
    for (;;) {
      if (!this.door) { yield; continue; }
      if (r === 'recepcjonista' || r === 'programista') {
        const id = r === 'recepcjonista' ? 'recepcja' : 'biurko', o = a.post && this.items.includes(a.post) ? a.post : this.items.find(o => o.id === id && (!o.clerk || !this.people.includes(o.clerk))); if (!o) { a.think = id === 'biurko' ? 'Potrzebuję biurka.' : 'Gdzie mam stanąć?'; a.thinkT = 3; yield* this.wander(a); continue; }
        if (a.post !== o || a.postKey !== o.data.x + '|' + o.data.z + '|' + o.data.r) { a.ready = false; a.post = o; o.clerk = a; a.postKey = o.data.x + '|' + o.data.z + '|' + o.data.r; const sd = r === 'recepcjonista' ? [1.75, -.5] : [0, -1], A = this.loc(o.data, ...sd), B = this.loc(o.data, ...o.def.staff.at); yield* this.walk(a, A.x, A.z); this.setPose(a, r === 'recepcjonista' ? 'walk' : 'siedz', .6); a.local = r === 'programista'; yield* this.slide(a, B.x, B.z, o.data.r * PI / 2, .8); this.setPose(a, r === 'recepcjonista' ? 'lada' : 'siedz'); a.ready = true; }
        yield* this.wait(a, 1, o.data.r * PI / 2); if (!this.items.includes(o)) { a.post = null; a.ready = false; a.local = false; this.setPose(a, 'stoi'); }
      } else if (r === 'sprzatacz') {
        const s = this.spots.filter(m => !m.res).sort((p, q) => hypot(p.position.x - a.x, p.position.z - a.z) - hypot(q.position.x - a.x, q.position.z - a.z))[0]; if (!a.mop) { a.mop = instantiate(this.mop); a.p.obj.add(a.mop); } if (!s) { yield* this.wander(a); continue; }
        s.res = 1; const d = atan2(s.position.x - a.x, s.position.z - a.z); yield* this.walk(a, s.position.x - sin(d) * .55, s.position.z - cos(d) * .55); this.setPose(a, 'mop'); yield* this.wait(a, 5 - a.emp.skill * .6, atan2(s.position.x - a.x, s.position.z - a.z)); this.delSpot(s); this.setPose(a, 'stoi');
      } else if (r === 'serwisant') {
        const o = this.items.filter(o => TRAIN.includes(o.def) && !o.busy && (o.data.broken || o.data.wear > 30)).sort((p, q) => (q.data.broken * 100 + q.data.wear) - (p.data.broken * 100 + p.data.wear))[0]; if (!o) { yield* this.wander(a); continue; }
        o.busy = a; a.using = o; const A = this.loc(o.data, ...o.def.use[0].acc); yield* this.walk(a, A.x, A.z); this.setPose(a, 'naprawa', .5); yield* this.wait(a, 10 - a.emp.skill * 1.2, atan2(o.data.x - a.x, o.data.z - a.z)); if (o.data.broken) this.ui.toast(`${a.name} naprawia: ${o.def.name}.`, 'good'); o.data.broken = false; o.data.wear = 0; o.busy = null; a.using = null; this.setPose(a, 'stoi');
      } else {
        const c = pick(this.people.filter(p => p.kind === 'client' && p.on && TRAIN.includes(p.on.def) && !p.coached)); if (!c) { yield* this.wander(a); continue; } c.coached = 1; const A = this.loc(c.on.data, ...c.on.def.use[0].acc); yield* this.walk(a, A.x, A.z); this.setPose(a, 'gest'); yield* this.wait(a, 6, atan2(c.x - a.x, c.z - a.z)); if (this.people.includes(c)) { this.note(c, 'trener', 4 + a.emp.skill * 1.6); if (random() < .2 + a.emp.skill * .08) this.earn('treningi personalne', 45, a); } this.setPose(a, 'stoi');
      }
    }
  }
  *wander(a) { const { w, d } = HALLS[this.S.level]; const c = this.free((random() - .5) * (w - 2), -1 - random() * (d - 2)); if (c >= 0 && random() < .5) yield* this.walk(a, cx(c), cz(c)); yield* this.wait(a, 2 + random() * 3); }
  /* --- dzień --- */
  marketing() { const S = this.S; return { site: this.siteScore() * .7, app: S.apps.some(a => a.rel) ? .15 + (this.app('push') ? .15 : 0) : 0, ads: S.ads > 0 ? .5 : 0 }; }
  siteScore() { const s = this.S.site; if (!s.pub) return 0; return min(1, .12 + Object.values(s.sec).filter(Boolean).length * .09 + (s.photo ? .16 : 0) + (s.head.length > 5 ? .08 : 0) + (s.desc.length > 40 ? .1 : 0)); }
  rate() { // klientów na sekundę gry
    const S = this.S, h = S.min / 60, curve = .55 + .75 * Math.exp(-((h - 8.5) ** 2) / 4) + 1.1 * Math.exp(-((h - 17.5) ** 2) / 7), m = this.marketing(), kinds = new Set(this.items.filter(o => TRAIN.includes(o.def)).map(o => o.id)).size; if (!this.trainCount()) return 0;
    return (.08 * curve * (.35 + S.rating / 5) * (1 + m.site + m.app + m.ads) * clamp(1.75 - S.price / this.value() * .75, .1, 1.35) * (.55 + kinds * .06 + this.trainCount() * .025)) + S.members * .3 / 380 * curve;
  }
  canOpen() { return ['wejscie', 'recepcja', 'bramki', 'szatnia'].filter(i => !this.has(i)).map(i => BYID[i].name.toLowerCase()).concat(this.trainCount() ? [] : ['sprzęt do ćwiczeń']); }
  update(real) {
    const S = this.S, dt = min(real, .05) * this.speed, sub = max(1, Math.ceil(dt / .06)); this.t += dt;
    if (S.open && this.speed) {
      S.min += dt * 2.5; this.acc = (this.acc || 0) + dt * this.rate(); const lim = [22, 32, 42][S.level]; if (this.acc >= 1) { this.acc = random() * .5; if (S.min < 1230 && this.people.length < lim && this.door) { const a = this.spawn({}, random() < .5 ? -15.6 : 15.6, 1.8 + random() * 2.2); a.gen = this.client(a); a.gen.next(); } }
      this.dev(dt); if (S.min >= 1320) this.endDay();
    }
    this.w.daylight(S.min);
    for (const a of [...this.people]) {
      if (a.gen && dt > 0) for (let i = 0; i < sub; i++) if (a.gen.next(dt / sub).done) { this.remove(a); a.gone = 1; break; } if (a.gone) continue; if (a.thinkT > 0) a.thinkT -= dt;
      const mv = a.pose === 'walk' || a.pose === 'stoi'; let px = 0, pz = 0; if (mv && !a.on) for (const b of this.people) if (b !== a) { const dx = a.x - b.x, dz = a.z - b.z, L = hypot(dx, dz); if (L < .55) { const k = (.55 - L) * .55, q = L < .01 ? a.ph * 9 : atan2(dx, dz); px += sin(q) * k; pz += cos(q) * k; } } const ls = min(1, real * 6); a.ox = (a.ox || 0) + (clamp(px, -.32, .32) - (a.ox || 0)) * ls; a.oz = (a.oz || 0) + (clamp(pz, -.32, .32) - (a.oz || 0)) * ls;
      const o = a.p.obj; o.position.set(a.x + a.ox, 0, a.z + a.oz); o.rotation.y = a.ry; a.tt += dt; const far = o.position.distanceToSquared(this.w.cam.position); a.p.lod(far > 170); if (far > 900 && (this.fr++ & 1)) continue; const pose = POSES[a.pose] || poses[a.pose]; a.p.animate(max(dt, .0001), p => pose(p, a.tt, a.part, a), a.local); if (a.mop) { const mp = a.pose === 'mop'; a.mop.position.set(-.18, 0, mp ? .55 + .14 * sin(a.tt * 5) : .3); a.mop.rotation.x = mp ? -.32 : 0; }
      if (a.part?.belt) a.part.belt.children[0].material.map.offset.y = (a.part.belt.off || 0) % 1;
    }
    for (const it of this.items) { const q = it.obj.parts; if (it.id === 'bramki') for (const [n, l] of [['A', -.5], ['B', .5]]) { const c = this.loc(it.data, l, 0), op = this.people.some(p => hypot(p.x - c.x, p.z - c.z) < .8); it[n] = (it[n] || 0) + ((op ? 1 : 0) - (it[n] || 0)) * min(1, real * 8); q[n + '0'].rotation.y = it[n] * 1.45; q[n + '1'].rotation.y = -it[n] * 1.45; } else if (it.id === 'wejscie') { const w = this.w.walk, op = this.people.some(p => hypot(p.x - it.data.x, p.z) < 1.7) || (w.on && hypot(w.x - it.data.x, w.z) < 2); it.o = (it.o || 0) + ((op ? 1 : 0) - (it.o || 0)) * min(1, real * 5); q.dL.position.x = it.o * .9; q.dR.position.x = -it.o * .9; } }
    for (let i = this.pops.length; i--;) if ((this.pops[i].age += real) > 1.6) this.pops.splice(i, 1);
    while (S.goal < GOALS.length && GOALS[S.goal][1](this)) { const g = GOALS[S.goal++]; this.earn('nagrody', g[2]); this.ui.goal(g); }
  }
  /* --- aplikacje --- */
  dev(dt) { const seats = this.people.filter(a => a.emp?.role === 'programista' && a.ready); let p = seats.reduce((s, a) => s + .035 + a.emp.skill * .04, 0) * dt; if (p) this.code(p); }
  code(p, app) { const S = this.S; for (const a of app ? [app] : S.apps) { const f = Object.keys(a.feats).find(k => a.feats[k] < 1); if (f) { a.feats[f] = min(1, a.feats[f] + p / FEATS[f].p); if (a.feats[f] >= 1) { a.bugs = min(9, a.bugs + 1 + floor(random() * 3)); this.ui.toast(`${a.name}: funkcja „${FEATS[f].n}” gotowa.`, 'good'); this.ui.refresh('aplikacje'); } return true; } if (a.bugs > 0) { a.fix = (a.fix || 0) + p / 9; if (a.fix >= 1) { a.fix = 0; a.bugs--; } return true; } } return false; }
  appRating(a) { const n = Object.values(a.feats).filter(v => v >= 1).length; return clamp(2.6 + n * .4 - a.bugs * .32, 1, 5); }
  endDay() {
    const S = this.S, T = S.today, hall = HALLS[S.level]; const fee = (k, v) => { if (v) { S.money -= v; T[k] = (T[k] || 0) - v; } }, inc = (k, v) => { if (v) { S.money += v; T[k] = (T[k] || 0) + v; } };
    fee('czynsz', hall.rent); fee('pensje', S.staff.reduce((s, e) => s + e.pay, 0)); fee('prąd', this.items.reduce((s, o) => s + o.def.power, 0)); if (S.site.pub) fee('strona i serwery', 15 + S.apps.filter(a => a.rel).length * 25); if (S.loan > 0) { const r = min(S.loan, 1150); S.loan -= r; fee('rata kredytu', r); }
    S.renew += S.members / 7; const n = floor(S.renew); S.renew -= n; inc('karnety', n * S.pass); const ch = S.members * clamp(.13 - S.rating * .022, .015, .1) * (this.app('wyzwania') ? .5 : 1); S.members = max(0, S.members - floor(ch + random()));
    if (S.site.pub) { const sc = this.siteScore(); S.site.vis = round((25 + S.day * 6) * sc * S.rating / 3 * (1 + random() * .4)); S.site.visits += S.site.vis; if (S.site.sec.zapisy) { const k = floor(S.site.vis * .025 + random()); S.members += k; inc('karnety online', k * S.pass); } }
    for (const a of S.apps) if (a.rel) { a.dl += round((S.members * .25 + 4) * this.appRating(a) / 5 + random() * 4); const q = this.appRating(a) / 5; if (a.feats.dieta >= 1) inc('aplikacje', round(a.dl * .9 * q)); if (a.feats.sklep >= 1) inc('aplikacje', round(a.dl * 1.3 * q)); }
    if (S.ads > 0) S.ads--; S.hist.push({ day: S.day, t: { ...T }, rating: S.rating, members: S.members, money: S.money }); if (S.hist.length > 60) S.hist.shift(); this.newCandidates(); for (const a of [...this.people]) if (a.kind === 'client') this.remove(a); for (const o of this.items) { o.q.length = 0; o.inside = 0; o.spots = []; if (!this.people.includes(o.busy)) o.busy = null; }
    const rep = S.hist[S.hist.length - 1]; S.day++; S.min = 360; S.today = {}; this.ui.dayEnd(rep); this.ui.save();
  }
}
const POSES = {
  walk: (p, t, q, a) => P.walk(p, a.ph), stoi: poses.stoi,
  mop(p, t) { P.stand(p, t); const k = sin(t * 5) * .14; p[P.HP] = .22; P.hands(p, [-.02, .95, .32 + k * .6], [-.18, 1.2, .2 + k * .35]); p[P.HEP] = .3; },
  naprawa(p, t) { P.hip(p, 0, .5, -.1, .35); P.feet(p, [.14, .09, .2], [-.12, .14, -.32]); p[P.FPR] = .7; P.knees(p, [.25, 0, 1]); const k = sin(t * 7) * .05; P.hands(p, [.12, .62 + k, .42], [-.12, .55 - k, .44]); p[P.HEP] = .25; },
  gest(p, t) { P.stand(p, t); const k = .5 + .5 * sin(t * 2.4); P.hands(p, [.24, 1.05 + .2 * k, .32], [-.2, 1.12, .24 + .1 * k]); },
};

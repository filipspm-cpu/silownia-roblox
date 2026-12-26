// Katalog: modele, ceny, miejsca użycia i pozy ćwiczących.
// Układ lokalny: ćwiczący patrzy w +Z, y w górę, metry.
import { Kit } from './kit.js';
import { P } from './human.js';

const { sin, cos, PI, max, min, abs } = Math;
const both = (f) => { f(-1); f(1); };
const lerp = (a, b, t) => a + (b - a) * t;
const wave = t => .5 - .5 * cos(t); // 0..1..0

/* ---------- modele ---------- */
const models = {
  bieznia(k) {
    k.box('black', .84, .15, 1.8, 0, .115, -.05, { r: .03 }).box('plastic', .13, .035, 1.5, -.33, .205, -.15, { r: .012 }).box('plastic', .13, .035, 1.5, .33, .205, -.15, { r: .012 });
    k.box('silver', .012, .03, 1.5, -.4, .2, -.15).box('silver', .012, .03, 1.5, .4, .2, -.15);
    k.box('plastic', .82, .2, .42, 0, .24, .72, { r: .07 }).box('accent', .5, .012, .2, 0, .345, .7, { r: .004 });
    k.cyl('rubber', [-.3, .17, -.93], [.3, .17, -.93], .05);
    both(s => {
      k.beam('silver', [s * .38, .2, .72], [s * .36, 1.2, .9], .06, .1, .02).tube('black', [[s * .34, 1.13, .85], [s * .345, 1.04, .7], [s * .345, 1.0, .4], [s * .345, .96, .3]], .021);
      k.cyl('plastic', [s * .27, 1.17, .76], [s * .27, 1.24, .78], .045, .045).box('rubber', .08, .04, .1, s * .3, .02, -.75).box('rubber', .08, .04, .1, s * .3, .02, .75);
    });
    k.box('plastic', .84, .13, .28, 0, 1.18, .86, { r: .04, rx: .2 }).box('plastic', .62, .42, .05, 0, 1.45, .98, { r: .02, rx: .22 }).quad('screen', .55, .33, 0, 1.45, .95, .22, PI);
    k.box('red', .035, .02, .035, 0, 1.25, .75).tube('silver', [[-.18, 1.2, .72], [0, 1.18, .64], [.18, 1.2, .72]], .016);
    k.part('belt').box('belt', .53, .02, 1.72, 0, .2, -.08, { r: .009 });
  },
  rower(k) {
    k.box('black', .5, .05, .08, 0, .05, -.5, { r: .02 }).box('black', .5, .05, .08, 0, .05, .52, { r: .02 });
    both(s => k.box('rubber', .06, .04, .1, s * .22, .02, -.5).box('rubber', .06, .04, .1, s * .22, .02, .52));
    k.beam('black', [0, .07, -.5], [0, .42, -.05], .06, .09).beam('black', [0, .07, .52], [0, .42, -.05], .06, .09).beam('black', [0, .38, -.02], [0, .72, -.2], .06, .1);
    k.beam('black', [0, .4, .0], [0, .78, .38], .06, .1).cyl('chrome', [0, .7, -.19], [0, .97, -.27], .022).cyl('chrome', [0, .76, .37], [0, 1.03, .32], .022);
    k.box('leather', .15, .06, .2, 0, 1.0, -.33, { r: .03 }).box('leather', .07, .05, .2, 0, 1.0, -.19, { r: .025 });
    k.box('black', .3, .035, .05, 0, 1.05, .33, { r: .015 });
    both(s => k.tube('rubber', [[s * .14, 1.05, .33], [s * .2, 1.06, .36], [s * .2, 1.09, .48], [s * .17, 1.14, .53]], .017));
    k.box('plastic', .2, .13, .03, 0, 1.18, .37, { rx: .4, r: .01 }).quad('screen', .17, .1, 0, 1.183, .353, .4, PI);
    k.box('accent', .07, .16, .62, .07, .4, .14, { r: .03 }).cyl('red', [0, .78, .3], [0, .85, .27], .018);
    k.part('wheel', [0, .36, .4]).lathe('silver', [[.02, -.012], [.2, -.012], [.21, -.022], [.245, -.022], [.245, .022], [.21, .022], [.2, .012], [.02, .012]], [0, .36, .4], [1, 0, 0], 40);
    for (let i = 0; i < 5; i++) { const a = i * PI * .4; k.cyl('accent', [-.014, .36 + sin(a) * .13, .4 + cos(a) * .13], [.014, .36 + sin(a) * .13, .4 + cos(a) * .13], .034); }
    k.part('crank', [0, .42, -.03]).cyl('chrome', [-.1, .42, -.03], [.12, .42, -.03], .022);
    k.beam('chrome', [.12, .42, -.03], [.12, .25, -.03], .02, .03).beam('chrome', [-.1, .42, -.03], [-.1, .59, -.03], .02, .03);
    k.box('black', .09, .025, .1, .17, .25, -.03).box('black', .09, .025, .1, -.15, .59, -.03);
  },
  wioslarz(k) {
    k.box('silver', .07, .07, 1.6, 0, .32, -.35, { r: .012 }).box('black', .5, .05, .07, 0, .04, -1.12, { r: .015 }).beam('black', [0, .05, -1.12], [0, .3, -1.08], .05).box('black', .56, .05, .07, 0, .04, .95, { r: .015 });
    k.beam('black', [0, .05, .95], [0, .4, .5], .06, .08).lathe('plastic', [[0, -.09], [.26, -.09], [.3, -.05], [.3, .05], [.26, .09], [0, .09]], [0, .42, .8], [1, 0, 0]);
    both(s => { for (let i = 0; i < 4; i++) k.lathe('grey', [[.06 + i * .05, 0], [.068 + i * .05, .004], [.076 + i * .05, 0]], [s * .09, .42, .8], [s, 0, 0]); k.lathe('accent', [[.25, 0], [.262, .005], [.275, 0]], [s * .09, .42, .8], [s, 0, 0]); k.box('plastic', .12, .025, .32, s * .12, .33, .42, { rx: -.75, r: .01 }).box('rubber', .13, .02, .04, s * .12, .37, .41, { rx: -.75 }); });
    k.beam('black', [0, .6, .85], [0, 1.0, .72], .035).box('plastic', .24, .17, .04, 0, 1.05, .69, { r: .012, rx: .2 }).quad('screen', .2, .12, 0, 1.05, .667, .2, PI);
    k.part('seat', [0, 0, 0]).box('leather', .3, .055, .24, 0, .425, 0, { r: .025 }).box('black', .13, .05, .2, 0, .38, 0);
    k.part('handle', [0, 0, 0]).cyl('black', [-.25, 0, 0], [.25, 0, 0], .016).box('wood', .1, .03, .03, 0, 0, .02);
    k.part('cable', [0, 0, 0]).cyl('chrome', [0, 0, 0], [0, 1, 0], .005, .005, 6);
  },
  orbitrek(k) {
    k.box('black', .1, .07, 1.5, 0, .06, 0, { r: .02 }).box('black', .62, .05, .08, 0, .045, -.72, { r: .02 }).box('black', .62, .05, .08, 0, .045, .72, { r: .02 });
    k.lathe('plastic', [[0, -.13], [.3, -.13], [.36, -.08], [.36, .08], [.3, .13], [0, .13]], [0, .42, -.6], [1, 0, 0]); both(s => k.lathe('accent', [[.2, 0], [.21, .006], [.24, 0]], [s * .13, .42, -.6], [s, 0, 0]));
    k.beam('black', [0, .08, .62], [0, 1.25, .5], .07, .1, .02).box('plastic', .42, .28, .05, 0, 1.42, .47, { r: .02, rx: .2 }).quad('screen', .36, .21, 0, 1.42, .44, .2, PI);
    k.tube('black', [[-.16, 1.05, .36], [-.12, 1.1, .5], [.12, 1.1, .5], [.16, 1.05, .36]], .016);
    for (const [n, s] of [['L', 1], ['R', -1]]) {
      k.part('ped' + n, [0, 0, 0]).box('plastic', .16, .035, .38, s * .15, 0, .02, { r: .015 }).box('rubber', .14, .01, .34, s * .15, .02, .02).beam('silver', [s * .15, -.02, -.5], [s * .15, -.02, .55], .035, .05);
      k.part('arm' + n, [s * .27, .75, .52]).beam('silver', [s * .27, .22, .52], [s * .27, .95, .52], .035).tube('rubber', [[s * .27, .95, .52], [s * .275, 1.2, .5], [s * .26, 1.42, .46], [s * .24, 1.5, .42]], .017);
    }
  },
  lawka(k) {
    k.box('black', .5, .06, .07, 0, .035, .62, { r: .015 }).beam('black', [0, .05, .6], [0, .34, .5], .07).box('black', .07, .07, 1.2, 0, .34, .0, { r: .012 });
    k.box('accentLeather', .3, .08, 1.22, 0, .42, .02, { r: .03 }).box('black', .26, .02, 1.16, 0, .375, .02);
    both(s => {
      k.beam('black', [s * .56, 0, -.52], [s * .56, 1.18, -.52], .075).box('black', .08, .06, .6, s * .56, .035, -.42, { r: .015 });
      k.box('silver', .05, .02, .11, s * .56, .98, -.45).box('silver', .05, .07, .015, s * .56, 1.01, -.4);
      k.cyl('silver', [s * .6, .55, -.52], [s * .82, .55, -.52], .024); k.plate('blue', s * .66, .55, -.52, .225).plate('green', s * .71, .55, -.52, .18);
    });
    k.box('black', 1.1, .07, .07, 0, .3, -.52, { r: .012 }).box('black', .6, .3, .02, 0, .15, -.56);
    k.part('bar', [0, 1.02, -.45]).barbell(1.02, -.45, [['red', .225], ['yellow', .2]]);
  },
  klatka(k) {
    both(s => {
      for (const z of [-.55, .45]) { k.beam('black', [s * .6, 0, z], [s * .6, 2.3, z], .075); k.box('accent', .079, .05, .079, s * .6, 2.27, z); for (let y = .35; y < 2.1; y += .1) k.cyl('silver', [s * .56 - s * .003, y, z], [s * .56 + s * .001, y, z], .009, .009, 8); }
      k.box('black', .075, .075, 1.1, s * .6, .04, -.05).box('black', .075, .075, 1.1, s * .6, 2.26, -.05).beam('silver', [s * .56, .62, -.55], [s * .56, .62, .45], .05, .06);
      k.box('silver', .05, .03, .12, s * .6, 1.4, .52).box('silver', .05, .08, .02, s * .6, 1.45, .57);
      k.cyl('silver', [s * .63, .5, -.55], [s * .86, .5, -.55], .024).plate('red', s * .69, .5, -.55).plate('blue', s * .74, .5, -.55).cyl('silver', [s * .63, 1.0, -.55], [s * .86, 1.0, -.55], .024).plate('yellow', s * .69, 1.0, -.55, .2).plate('green', s * .74, 1.0, -.55, .18);
    });
    k.box('black', 1.2, .075, .075, 0, 2.26, -.55).box('black', 1.2, .075, .075, 0, .04, -.55).cyl('chrome', [-.6, 2.22, .45], [.6, 2.22, .45], .018).box('accent', .55, .13, .02, 0, 2.26, .5);
    k.box('wood', 1.1, .02, .9, 0, .012, -.05, { r: .004 });
    k.part('bar', [0, 1.45, .52]).barbell(1.45, .52, [['red', .225], ['red', .225], ['green', .16]], 1.08);
  },
  suwnica(k) {
    both(s => {
      k.beam('silver', [s * .3, .3, -.05], [s * .3, 1.42, 1.07], .055).box('black', .08, .07, 2.0, s * .42, .04, .1).beam('black', [s * .42, .05, 1.05], [s * .3, 1.42, 1.07], .07).beam('black', [s * .42, .05, -.1], [s * .3, .36, -.02], .07);
      k.tube('black', [[s * .3, .42, -.32], [s * .37, .45, -.2], [s * .37, .52, -.1]], .017);
    });
    k.box('black', .9, .07, .07, 0, .04, 1.05).box('black', .9, .07, .07, 0, .04, -.85).beam('black', [0, .05, -.85], [0, .7, -.86], .07).box('black', .3, .06, .7, 0, .24, -.45);
    k.box('accentLeather', .44, .09, .42, 0, .33, -.3, { r: .035, rx: -.12 }).box('accentLeather', .44, .8, .09, 0, .69, -.74, { r: .035, rx: -.62 }).box('leather', .28, .16, .08, 0, 1.03, -.97, { r: .03, rx: -.62 });
    k.part('sled', [0, .95, .6]).box('grey', .62, .46, .03, 0, .95, .6, { rx: PI / 4, r: .01 }).box('black', .5, .06, .1, 0, .98, .68, { rx: PI / 4 });
    both(s => { k.cyl('silver', [s * .3, 1.02, .68], [s * .62, 1.02, .68], .024); k.plate('red', s * .4, 1.02, .68).plate('red', s * .45, 1.02, .68).plate('blue', s * .5, 1.02, .68); });
  },
  wyciag(k) {
    k.box('black', .55, .07, .1, 0, .04, .7).box('black', .55, .07, .1, 0, .04, -.55).box('black', .08, .07, 1.3, 0, .04, .08);
    both(s => k.beam('black', [s * .24, .05, .7], [s * .24, 2.2, .7], .06, .08)); k.box('black', .56, .08, .1, 0, 2.2, .7).beam('black', [0, 2.2, .7], [0, 2.3, .02], .07);
    for (let i = 0; i < 14; i++) k.box(i < 6 ? 'iron' : 'black', .3, .045, .12, 0, .14 + i * .05, .7, { r: .004 }); both(s => k.cyl('chrome', [s * .1, .08, .7], [s * .1, 2.15, .7], .011));
    both(s => k.box('glass', .01, 1.5, .2, s * .2, .9, .7));
    k.cyl('plastic', [-.02, 2.24, .04], [.02, 2.24, .04], .055).cyl('plastic', [-.02, 2.16, .64], [.02, 2.16, .64], .055);
    k.beam('black', [0, .05, 0], [0, .46, -.02], .07).box('accentLeather', .36, .08, .36, 0, .5, -.03, { r: .03 }).beam('black', [0, .3, .3], [0, .74, .3], .05).cyl('leather', [-.26, .73, .27], [.26, .73, .27], .055);
    k.part('bar', [0, 1.95, .04]).tube('chrome', [[-.55, 1.87, .04], [-.42, 1.94, .04], [0, 1.95, .04], [.42, 1.94, .04], [.55, 1.87, .04]], .015).box('chrome', .03, .08, .02, 0, 1.98, .04); both(s => k.cyl('rubber', [s * .56, 1.865, .04], [s * .44, 1.93, .04], .019));
    k.part('cable', [0, 0, 0]).cyl('black', [0, 0, 0], [0, 1, 0], .004, .004, 6);
  },
  brama(k) {
    both(s => {
      const X = s * 1.3; k.box('black', .3, .06, .8, X, .035, 0, { r: .015 }).beam('black', [X, .05, -.14], [X, 2.25, -.14], .06).beam('black', [X, .05, .14], [X, 2.25, .14], .06).beam('silver', [X - s * .14, .05, 0], [X - s * .14, 2.22, 0], .05);
      for (let i = 0; i < 14; i++) k.box(i < 5 ? 'iron' : 'black', .12, .045, .2, X, .13 + i * .05, 0, { r: .004 }); k.cyl('chrome', [X, .1, -.06], [X, 2.2, -.06], .01).cyl('chrome', [X, .1, .06], [X, 2.2, .06], .01);
      k.box('plastic', .09, .16, .1, X - s * .15, 1.95, 0, { r: .02 }).cyl('silver', [X - s * .2, 1.95, -.02], [X - s * .2, 1.95, .02], .045).box('accent', .012, .5, .22, X + s * .06, 1.7, 0);
      const n = s > 0 ? 'L' : 'R'; k.part('h' + n, [0, 0, 0]).cyl('rubber', [0, 0, -.06], [0, 0, .06], .017).tube('black', [[0, 0, -.06], [s * .07, .03, -.02], [s * .07, .03, .02], [0, 0, .06]], .007); k.part('c' + n, [0, 0, 0]).cyl('black', [0, 0, 0], [0, 1, 0], .004, .004, 6); k.part('root');
    });
    k.box('black', 2.7, .09, .09, 0, 2.27, 0).cyl('chrome', [-.5, 2.12, 0], [.5, 2.12, 0], .017); both(s => k.beam('black', [s * .5, 2.12, 0], [s * .5, 2.27, 0], .04));
  },
  hantle(k) {
    both(s => k.box('black', .07, .06, .55, s * .9, .035, .5).beam('black', [s * .9, .05, .7], [s * .9, 1.05, .62], .07));
    [[.3, .5, .075, .15], [.62, .56, .066, .14], [.94, .62, .055, .12]].forEach(([y, z, r, L]) => {
      k.box('black', 1.8, .02, .13, 0, y - .04, z - .09, { rx: -.35 }).box('black', 1.8, .02, .13, 0, y - .01, z + .1, { rx: -.35 });
      const n = 8; for (let i = 0; i < n; i++) k.dumbbell(-.78 + i * 1.56 / (n - 1), y + r + .0, z, r * (1 - i * .02), L, [0, -.17, .98].map((v, j) => j ? v : 0));
    });
    k.part('dL', [0, 0, 0]).dumbbell(0, 0, 0, .052, .12).part('dR', [0, 0, 0]).dumbbell(0, 0, 0, .052, .12);
  },
  mata(k) {
    k.box('accent', .7, .014, 1.85, 0, .012, 0, { r: .005 }).box('fabric', .62, .003, 1.77, 0, .02, 0, { r: .001 });
    k.ball('blue', .16, .68, .16, .6).cyl('black', [.55, .07, -.55], [.55, .07, -.15], .07).box('wood', .1, .08, .22, .68, .04, .15, { r: .01 });
  },
  worek(k) {
    k.box('black', 1.2, .07, .08, 0, .04, .85).box('black', .08, .07, 1.0, -.55, .04, .4).box('black', .08, .07, 1.0, .55, .04, .4).beam('black', [0, .05, .85], [0, 2.35, .85], .09).beam('black', [0, 2.32, .88], [0, 2.32, .15], .08).beam('black', [0, 1.9, .85], [0, 2.3, .45], .05);
    both(s => k.plate('blue', s * .3, .24, .85, .2).beam('black', [s * .55, .06, .85], [0, .7, .85], .05));
    k.part('bag', [0, 2.28, .3]); for (const [a, b] of [[.11, 0], [-.11, 0], [0, .11], [0, -.11]]) k.cyl('chrome', [a, 1.72, .3 + b], [0, 2.28, .3], .007, .007, 6);
    k.lathe('leather', [[0, .62], [.14, .62], [.17, .65], [.175, 1.0]], [0, 0, .3]).lathe('accentLeather', [[.175, 1.0], [.178, 1.02], [.178, 1.34], [.175, 1.36]], [0, 0, .3]).lathe('leather', [[.175, 1.36], [.17, 1.7], [.14, 1.73], [0, 1.73]], [0, 0, .3]);
  },
  recepcja(k) {
    k.box('white', 2.8, 1.05, .1, 0, .525, .5, { r: .02 }).box('wood', 1.7, .8, .03, .45, .53, .56, { r: .006 }).box('accent', 2.8, .05, .03, 0, .08, .56).box('wood', 2.95, .045, .42, 0, 1.075, .42, { r: .012 });
    both(s => k.box('white', .08, 1.05, .8, s * 1.37, .525, .15, { r: .02 })); k.box('wood', 2.65, .035, .55, 0, .76, .2, { r: .01 }).box('black', .5, .72, .45, -.95, .37, .15);
    k.box('black', .24, .015, .16, .2, .785, .2).box('black', .04, .22, .03, .2, .88, .24).box('black', .56, .34, .025, .2, 1.13, .24, { r: .008 }).quad('code', .53, .31, .2, 1.13, .226, 0, PI).box('plastic', .4, .016, .13, .2, .787, .03, { r: .005 });
    k.box('plastic', .09, .035, .16, -.45, 1.115, .47, { rx: -.35 }).quad('screen', .07, .06, -.45, 1.14, .47, -PI / 2 - .3, 0);
    for (let i = 0; i < 5; i++) k.cyl(['red', 'blue', 'green', 'yellow', 'white'][i], [.85 + i * .1, 1.1, .4], [.85 + i * .1, 1.28, .4], .035).cyl('black', [.85 + i * .1, 1.28, .4], [.85 + i * .1, 1.32, .4], .02);
    k.cyl('white', [-1.15, 1.1, .4], [-1.15, 1.22, .4], .06, .075); plantLeaves(k, -1.15, 1.2, .4, .3, 12);
  },
  bramki(k) {
    for (const x of [-1, 0, 1]) {
      k.box('silver', .2, .92, 1.25, x, .48, 0, { r: .05 }).box('black', .21, .025, 1.27, x, .95, 0, { r: .01 }).box('black', .22, .06, 1.2, x, .03, 0);
      k.box('ledG', .06, .008, .1, x, .966, .45).box('plastic', .13, .03, .16, x, .975, .3, { r: .01 }).box('glass', .012, .5, .9, x + .101, .55, 0);
    }
    for (const [n, a, b] of [['A0', -1, 1], ['A1', 0, -1], ['B0', 0, 1], ['B1', 1, -1]]) k.part(n, [a + b * .1, 0, 0]).box('glass', .36, .62, .014, a + b * .29, .62, 0, { r: .006 }).box('accent', .03, .62, .02, a + b * .115, .62, 0);
  },
  wejscie(k) { // środek w płaszczyźnie ściany
    for (const x of [-1.03, 1.03]) k.box('black', .07, 2.5, .26, x, 1.25, 0); k.box('black', 2.13, .09, .26, 0, 2.47, 0).box('black', 2.13, .02, .3, 0, .01, 0).box('accent', 2.6, .09, 1.1, 0, 2.62, .5, { r: .02 }); both(s => k.cyl('silver', [s * 1.15, 2.66, .95], [s * 1.15, 3.25, .02], .012));
    k.box('rubber', 1.7, .015, 1.0, 0, .012, .75);
    for (const [n, s] of [['L', 1], ['R', -1]]) k.part('d' + n, [0, 0, 0]).box('glass', .94, 2.34, .02, s * .49, 1.23, .03).box('black', .05, 2.36, .045, s * .04, 1.23, .03).box('black', .05, 2.36, .045, s * .95, 1.23, .03).box('black', .94, .08, .045, s * .49, .07, .03).box('black', .94, .06, .045, s * .49, 2.38, .03).cyl('chrome', [s * .12, .85, .08], [s * .12, 1.45, .08], .014).box('accent', .84, .06, .006, s * .5, 1.45, .045);
  },
  szatnia(k) {
    const W = 5, D = 4, H = 2.5;
    k.box('tile', W, .02, D, 0, .012, 0, { r: 0 }).box('plaster', W, H, .1, 0, H / 2, -D / 2 + .05, { r: 0 });
    both(s => k.box('plaster', .1, H, D, s * (W / 2 - .05), H / 2, 0, { r: 0 }).box('plaster', 1.95, H, .1, s * 1.525, H / 2, D / 2 - .05, { r: 0 }).box('black', .06, 2.2, .13, s * .55, 1.1, D / 2 - .05).box('accent', 1.9, .12, .012, s * 1.525, 1.1, D / 2 + .004));
    k.box('plaster', 1.1, .3, .1, 0, 2.35, D / 2 - .05, { r: 0 }).box('black', 1.16, .06, .13, 0, 2.2, D / 2 - .05);
    const loc = (x, z, ry) => { const f = (a, b) => [x + a * cos(ry) + b * sin(ry), z - a * sin(ry) + b * cos(ry)]; const o = { ry, r: .006 };
      k.box('grey', .39, 1.86, .44, x, .98, z, { ry, r: 0 });
      for (const y of [.52, 1.44]) { const [a, b] = f(0, .225); k.box((abs(x * 7 + z * 13) | 0) % 5 ? 'white' : 'accent', .37, .89, .018, a, y, b, o); const [c, d] = f(.14, .238); k.box('chrome', .018, .09, .015, c, y, d, o); for (let i = 0; i < 3; i++) { const [e, g] = f(0, .236); k.box('black', .16, .008, .004, e, y + .33 + i * .025, g, { ry, r: 0 }); } } };
    for (let i = 0; i < 9; i++) loc(-1.6 + i * .4, -1.68, 0); for (let i = 0; i < 6; i++) { loc(-2.18, -1.2 + i * .4, PI / 2); loc(2.18, -1.2 + i * .4, -PI / 2); }
    k.box('wood', 1.9, .05, .36, 0, .46, 0, { r: .015 }); both(s => k.beam('black', [s * .75, 0, 0], [s * .75, .44, 0], .06, .3)); k.box('towel', .3, .05, .22, .5, .51, 0, { r: .02 }).box('blue', .42, .24, .24, -.5, .6, 0, { r: .08 }).tube('black', [[-.6, .7, 0], [-.5, .82, 0], [-.4, .7, 0]], .012);
    k.box('lightOn', 1.4, .03, .12, 0, 2.45, -D / 2 + .16);
  },
  lazienka(k) {
    const W = 4, D = 3, H = 2.5;
    k.box('tile', W, .02, D, 0, .012, 0, { r: 0 }).box('tile', W, H, .1, 0, H / 2, -D / 2 + .05, { r: 0 });
    both(s => k.box('tile', .1, H, D, s * (W / 2 - .05), H / 2, 0, { r: 0 }).box('tile', 1.45, H, .1, s * 1.275, H / 2, D / 2 - .05, { r: 0 }).box('black', .06, 2.2, .13, s * .55, 1.1, D / 2 - .05));
    k.box('tile', 1.1, .3, .1, 0, 2.35, D / 2 - .05, { r: 0 });
    for (const x of [-1.45, -.45]) { k.box('white', .9, .05, .9, x, .04, -.95, { r: .02 }).box('glass', .02, 1.95, .9, x + .47, 1.02, -.95).box('chrome', .025, 1.95, .025, x + .47, 1.02, -.5).tube('chrome', [[x, 1.0, -1.38], [x, 2.05, -1.38], [x, 2.15, -1.25], [x, 2.12, -1.1]], .012).cyl('chrome', [x, 2.12, -1.1], [x, 2.09, -1.1], .02, .1).box('chrome', .16, .05, .05, x, 1.05, -1.37); }
    k.box('white', .95, .08, .42, 1.35, .85, -1.18, { r: .03 }).lathe('white', [[.02, 0], [.12, .02], [.17, .09], [.18, .1]], [1.35, .8, -1.12]).tube('chrome', [[1.35, .88, -1.32], [1.35, 1.05, -1.32], [1.35, 1.07, -1.22], [1.35, 1.0, -1.18]], .011).box('mirror', .9, .8, .02, 1.35, 1.5, -1.38).box('lightOn', .8, .04, .05, 1.35, 1.95, -1.37).box('wood', .9, .5, .36, 1.35, .55, -1.2);
    k.box('white', .4, .34, .18, 1.75, .8, .35, { r: .03, ry: PI / 2 }).lathe('white', [[.1, 0], [.12, .1], [.19, .34], [.2, .4], [.13, .41], [.1, .3]], [1.52, 0, .35]);
  },
  prysznicSpot() {},
  bar(k) {
    k.box('black', 2.3, 1.05, .1, 0, .525, .3, { r: .02 }).box('wood', 2.5, .05, .55, 0, 1.08, .2, { r: .015 }).box('accent', 2.3, .3, .02, 0, .75, .355); both(s => k.box('black', .08, 1.05, .6, s * 1.13, .525, .0));
    k.box('black', 2.3, 2.1, .06, 0, 1.05, -.7).box('wood', 2.2, .035, .24, 0, 1.3, -.56).box('wood', 2.2, .035, .24, 0, 1.68, -.56).box('white', 2.2, .9, .4, 0, .45, -.5).box('lightOn', 2.1, .015, .02, 0, 1.66, -.45);
    for (let i = 0; i < 9; i++) { const c = ['accent', 'black', 'white', 'blue', 'yellow'][i % 5], x = -.95 + i * .24; k.cyl(c, [x, 1.32, -.56], [x, 1.52, -.56], .075).cyl('black', [x, 1.52, -.56], [x, 1.55, -.56], .078); k.cyl(['blue', 'accent', 'green', 'white'][i % 4], [x, 1.7, -.56], [x, 1.86, -.56], .04, .045).cyl('black', [x, 1.86, -.56], [x, 1.9, -.56], .03); }
    k.cyl('black', [.7, 1.1, .1], [.7, 1.22, .1], .08, .07).cyl('glass', [.7, 1.22, .1], [.7, 1.48, .1], .06, .08).cyl('black', [.7, 1.48, .1], [.7, 1.51, .1], .083).box('plastic', .22, .16, .12, -.75, 1.2, .1, { r: .02 }).quad('screen', .18, .11, -.75, 1.2, .165);
    for (const x of [-.7, 0, .7]) k.cyl('chrome', [x, .02, .75], [x, .7, .75], .025).cyl('black', [x, 0, .75], [x, .03, .75], .2, .18, 28).cyl('leather', [x, .7, .75], [x, .77, .75], .17, .18, 28);
  },
  automat(k) {
    k.box('black', .95, 1.9, .8, 0, .96, 0, { r: .03 }).box('accent', .95, .22, .02, 0, 1.76, .4).box('white', .6, 1.3, .02, -.12, 1.0, .385).box('glass', .62, 1.32, .02, -.12, 1.0, .41).box('plastic', .2, .5, .03, .33, 1.2, .405).quad('screen', .15, .12, .33, 1.33, .422).box('rubber', .6, .16, .02, -.12, .22, .405);
    for (let r = 0; r < 5; r++) { k.box('silver', .6, .012, .06, -.12, .44 + r * .24, .385); for (let i = 0; i < 6; i++) k.cyl(['blue', 'red', 'green', 'yellow', 'accent', 'white'][(i + r * 2) % 6], [-.37 + i * .1, .45 + r * .24, .375], [-.37 + i * .1, .61 + r * .24, .375], .036); }
  },
  woda(k) { k.box('white', .34, 1.0, .34, 0, .5, 0, { r: .03 }).box('black', .26, .24, .06, 0, .76, .15, { r: .01 }).cyl('blue', [-.05, .8, .18], [-.05, .84, .18], .015).cyl('red', [.05, .8, .18], [.05, .84, .18], .015).lathe('water', [[0, 1.0], [.05, 1.0], [.06, 1.06], [.13, 1.1], [.135, 1.4], [.12, 1.44], [0, 1.45]], [0, 0, 0]).cyl('white', [.2, .75, .05], [.2, 1.0, .05], .035); },
  sofa(k) { k.box('fabric', 1.9, .22, .8, 0, .28, 0, { r: .06 }).box('fabric', 1.9, .45, .2, 0, .6, -.32, { r: .08, rx: -.12 }); both(s => k.box('fabric', .2, .38, .8, s * .9, .42, 0, { r: .07 }).box('fabric', .82, .15, .62, s * .41, .45, .06, { r: .06 }).box('wood', .05, .16, .05, s * .8, .08, .3).box('wood', .05, .16, .05, s * .8, .08, -.3)); k.box('accent', .38, .38, .12, -.55, .66, -.12, { r: .055, rx: -.3, rz: .15 }); },
  roslina(k) { k.lathe('white', [[0, 0], [.16, 0], [.22, .4], [.2, .4], [.19, .36], [0, .36]], [0, 0, 0]).cyl('soil', [0, .34, 0], [0, .365, 0], .19); plantLeaves(k, 0, .36, 0, 1.05, 26); },
  lustro(k) { k.box('black', 2.0, 2.1, .04, 0, 1.15, 0, { r: .01 }).box('mirror', 1.94, 2.04, .012, 0, 1.15, .02, { r: 0 }).box('black', 2.0, .1, .2, 0, .05, 0); },
  telewizor(k) { k.box('black', .7, .03, .4, 0, .02, 0).beam('black', [0, .03, -.03], [0, 1.6, -.03], .07).box('black', 1.35, .78, .05, 0, 1.65, .02, { r: .01 }).quad('tv', 1.3, .73, 0, 1.65, .047); },
  scianka(k) { k.box('black', 2.0, .06, .06, 0, .03, 0).box('black', 2.0, .05, .05, 0, 2.2, 0); both(s => k.box('black', .05, 2.2, .06, s * .975, 1.1, 0)); k.box('glass', 1.9, 2.1, .015, 0, 1.12, 0).box('accent', 1.9, .07, .018, 0, 1.2, 0); },
  biurko(k) {
    k.box('wood', 1.5, .04, .7, 0, .74, .25, { r: .01 }); both(s => k.beam('black', [s * .68, 0, -.05], [s * .68, .72, -.05], .05).beam('black', [s * .68, 0, .55], [s * .68, .72, .55], .05).box('black', .05, .05, .6, s * .68, .03, .25)); k.box('black', .26, .015, .18, 0, .765, .42).box('black', .04, .2, .03, 0, .86, .46).box('black', .72, .42, .025, 0, 1.12, .45, { r: .008 }).quad('code', .69, .385, 0, 1.12, .436, 0, PI).box('plastic', .42, .016, .14, 0, .768, .12, { r: .005 }).box('plastic', .06, .025, .1, .32, .77, .12, { r: .011 }).cyl('white', [-.55, .76, .2], [-.55, .86, .2], .038).box('white', .21, .01, .29, .52, .765, .3, { ry: .2 });
    k.cyl('chrome', [0, .1, -.35], [0, .45, -.35], .03); for (let i = 0; i < 5; i++) { const a = i * PI * .4; k.beam('black', [0, .1, -.35], [cos(a) * .28, .07, -.35 + sin(a) * .28], .04).ball('rubber', .035, cos(a) * .28, .035, -.35 + sin(a) * .28); } k.box('leather', .48, .08, .46, 0, .47, -.35, { r: .035 }).box('leather', .44, .6, .07, 0, .88, -.6, { r: .03, rx: -.1 });
  },
};
function plantLeaves(k, x, y, z, h, n) {
  for (let i = 0; i < n; i++) {
    const a = i * 2.4, t = .35 + .65 * (i / n), out = h * .42 * (1.15 - t * .6), H = h * t;
    const p = [[x, y, z], [x + cos(a) * out * .3, y + H * .6, z + sin(a) * out * .3], [x + cos(a) * out, y + H, z + sin(a) * out]];
    k.tube('leaf2', p, h * .008, 6);
    k.ball(i % 3 ? 'leaf' : 'leaf2', h * .14, p[2][0], p[2][1], p[2][2], [.55, .06, 1.25], { ry: PI / 2 - a, rx: .5 });
  }
}

/* ---------- pozy (p = tablica pozy, t = czas, q = części ruchome) ---------- */
const stretch = (o, a, b) => { // walec 0..1 na osi Y rozciągnięty a→b
  const dx = b[0] - a[0], dy = b[1] - a[1], dz = b[2] - a[2], L = Math.hypot(dx, dy, dz) || .001;
  o.position.set(...a); o.scale.set(1, L, 1); o.up; o.quaternion.setFromUnitVectors(o._u ||= o.up.clone(), (o._d ||= o.up.clone()).set(dx / L, dy / L, dz / L));
};
const rep = (t, per) => { const f = (t / per) % 1; return f < .4 ? wave(f / .4 * PI) : f < .5 ? 1 : 1 - wave((f - .5) / .5 * PI); };
const poses = {
  bieznia(p, t, q, u) { P.run(p, t * 7.4, .36, .22); p[P.HZ] += .1; q.belt.off = t * 2.6; },
  rower(p, t, q) {
    const a = t * 8.2, R = .17, c = q.crank; c.rotation.x = a; q.wheel.rotation.x = a * 2.6;
    P.hip(p, 0, 1.07, -.24, .55); p[P.SP] = .25; p[P.CP] = .1; p[P.HEP] = -.5; p[P.HRL] = sin(a) * .04;
    P.hands(p, [.19, 1.12, .43], [-.19, 1.12, .43]); P.elbows(p, [.7, -.5, -.3]);
    const y = s => .42 - cos(a) * R * s, z = s => -.03 - sin(a) * R * s;
    P.feet(p, [.165, y(1) + .1, z(1) - .05], [-.15, y(-1) + .1, z(-1) - .05]); p[P.FPL] = .15 + .2 * sin(a); p[P.FPR] = .15 - .2 * sin(a);
  },
  wioslarz(p, t, q) {
    const k = rep(t, 2.3), zs = lerp(.02, -.5, min(1, k * 1.25)), lean = lerp(.35, -.32, max(0, k * 1.5 - .5));
    q.seat.position.z = zs; P.hip(p, 0, .54, zs, lean); p[P.SP] = .12; p[P.HEP] = -lean * .5;
    const hz = zs + lerp(.62, .2, k), hy = lerp(.72, .86, k); P.hands(p, [.17, hy, hz], [-.17, hy, hz]); P.elbows(p, [.6, -.4, -.8]);
    P.feet(p, [.12, .41, .38], [-.12, .41, .38]); p[P.FPL] = p[P.FPR] = -.75;
    q.handle.position.set(0, hy, hz + .07); stretch(q.cable, [0, hy, hz + .07], [0, .55, .62]);
  },
  orbitrek(p, t, q) {
    const a = t * 5; P.hip(p, 0, 1.18 + .012 * cos(2 * a), -.02, .06); p[P.CYW] = sin(a) * .16; p[P.HYW] = -sin(a) * .08;
    const f = s => [s * .15, .32 + .09 * cos(a + (s > 0 ? 0 : PI)), .02 + .22 * sin(a + (s > 0 ? 0 : PI))];
    for (const [n, s] of [['L', 1], ['R', -1]]) { const F = f(s); q['ped' + n].position.set(0, F[1], F[2]); const r = sin(a + (s > 0 ? PI : 0)) * .24; q['arm' + n].rotation.x = r; P.hand(p, s, [s * .255, .75 + .7 * cos(r), .47 + .7 * sin(r)]); P.foot(p, s, [F[0], F[1] + .11, F[2] - .03]); }
    P.elbows(p, [.6, -.7, -.4]);
  },
  lawka(p, t, q) {
    const k = rep(t, 2.8); P.hip(p, 0, .57, .3, -PI / 2); p[P.HEP] = .1; P.feet(p, [.27, .09, .62], [-.27, .09, .62]); P.knees(p, [.3, 1, .3]);
    const y = lerp(.86, 1.18, k), z = lerp(-.07, -.17, k); P.hands(p, [.34, y - .05, z], [-.34, y - .05, z]); P.elbows(p, [.9, -.7, .25]); q.bar.position.set(0, y + .02, z);
  },
  klatka(p, t, q) {
    const k = 1 - rep(t, 3.2), h = lerp(.93, .54, k); P.hip(p, 0, h, lerp(-.02, -.24, k), lerp(.06, .62, k)); p[P.HEP] = -lerp(0, .42, k);
    P.feet(p, [.2, .115, 0], [-.2, .115, 0]); P.knees(p, [.35, 0, 1]);
    const L = .47, a = lerp(.06, .62, k), y = h + cos(a) * L + .06, z = lerp(-.02, -.24, k) + sin(a) * L - .1;
    P.hands(p, [.36, y - .03, z + .02], [-.36, y - .03, z + .02]); P.elbows(p, [.35, -1, -.6]); q.bar.position.set(0, y, z);
  },
  suwnica(p, t, q) {
    const k = rep(t, 3), d = lerp(-.17, .1, k); P.hip(p, 0, .47, -.38, -.62); p[P.HEP] = .35; P.hands(p, [.36, .5, -.14], [-.36, .5, -.14]); P.elbows(p, [1, -.2, -.6]);
    q.sled.position.set(0, .95 + d, .6 + d); P.feet(p, [.15, .87 + d, .5 + d], [-.15, .87 + d, .5 + d]); P.knees(p, [.25, 1, -.1]); p[P.FPL] = p[P.FPR] = -.8;
  },
  wyciag(p, t, q) {
    const k = rep(t, 2.6), y = lerp(1.93, 1.32, k), z = lerp(.04, .15, k); P.hip(p, 0, .63, -.06, lerp(0, -.16, k)); p[P.HEP] = -.12; P.feet(p, [.15, .09, .33], [-.15, .09, .33]);
    P.hands(p, [.42, y - .05, z], [-.42, y - .05, z]); P.elbows(p, [.8, -1, -.1]); q.bar.position.set(0, y, z); stretch(q.cable, [0, y + .06, z], [0, 2.24, .09]);
  },
  brama(p, t, q) {
    const k = rep(t, 2.8); P.hip(p, 0, .9, -.05, .14); p[P.SP] = .06; P.feet(p, [.12, .09, .14], [-.12, .09, -.22]);
    for (const s of [1, -1]) { const h = [s * lerp(.72, .07, k), lerp(1.3, 1.12, k), lerp(.12, .5, k)], n = s > 0 ? 'L' : 'R'; P.hand(p, s, h); q['h' + n].position.set(...h); stretch(q['c' + n], h, [s * 1.1, 1.95, 0]); } P.elbows(p, [.9, -.1, -.9]);
  },
  hantle(p, t, q) {
    P.stand(p, t); p[P.HZ] = -.35; P.feet(p, [.13, .09, -.35], [-.13, .09, -.35]);
    for (const s of [1, -1]) { const k = rep(t + (s > 0 ? 0 : 1.2), 2.4), a = k * 2.35, h = [s * .23, 1.14 - .3 * cos(a), -.35 + .02 + .28 * sin(a)]; P.hand(p, s, h); q['d' + (s > 0 ? 'L' : 'R')].position.set(h[0], h[1] - .07 * cos(a), h[2] + .07 * sin(a)); } P.elbows(p, [.1, -.2, -1]);
  },
  mata(p, t) {
    const ph = (t / 12) % 1;
    if (ph < .5) { const k = rep(t, 2.2); P.hip(p, 0, .13, -.12, lerp(-1.5, -.75, k)); p[P.SP] = lerp(0, .5, k); p[P.CP] = lerp(0, .3, k); p[P.HEP] = .2; P.feet(p, [.12, .1, .38], [-.12, .1, .38]); P.knees(p, [0, 1, 0]); const c = lerp(1.5, .2, k); P.hands(p, [.13, .2 + .32 * cos(c) + .05, -.12 - .5 * sin(c)], [-.13, .2 + .32 * cos(c) + .05, -.12 - .5 * sin(c)]); P.elbows(p, [1, .3, 0]); }
    else { const k = rep(t, 2.2), y = lerp(.2, .43, k); P.hip(p, 0, y * .62 + .1, -.05, lerp(1.5, 1.27, k)); p[P.HEP] = -.35; P.hands(p, [.24, .07, .46], [-.24, .07, .46]); P.elbows(p, [1, .1, -.5]); P.feet(p, [.09, .13, -.86], [-.09, .13, -.86]); P.knees(p, [0, -1, .2]); p[P.FPL] = p[P.FPR] = 1.15; }
  },
  worek(p, t, q) {
    const c = (t * 1.35) % 2, L = c < 1, f = max(0, sin(min(1, (c % 1) * 2.2) * PI)); P.stand(p, t); P.hip(p, 0, .88 + .012 * sin(t * 8), -.42, .1); p[P.HYW] = -.25; p[P.CYW] = (L ? -.25 : .55) * f; P.feet(p, [.15, .09, -.2], [-.15, .1, -.65]);
    P.hands(p, L ? [lerp(.13, .02, f), 1.36, lerp(-.14, .08, f)] : [.13, 1.4, -.14], L ? [-.12, 1.38, -.2] : [lerp(-.12, -.02, f), 1.33, lerp(-.2, .08, f)]); P.elbows(p, [.5, -1, 0]); p[P.HEP] = .1;
    q.bag.rotation.x = -.05 * f - .025 * sin(t * 4); q.bag.rotation.z = .03 * sin(t * 2.1);
  },
  siedz(p, t) { P.hip(p, 0, .6, -.36, .05); p[P.HEP] = .08; P.feet(p, [.12, .09, .0], [-.12, .09, .0]); P.hands(p, [.13, .82 + .008 * sin(t * 17), .06], [-.13, .82 + .008 * sin(t * 13 + 1), .06]); P.elbows(p, [.6, -.6, -.6]); },
  sofa(p, t) { P.hip(p, 0, .6, -.05, -.18); p[P.HEP] = .2; P.feet(p, [.14, .09, .42], [-.14, .09, .42]); P.hands(p, [.14, .66, .22], [-.14, .66, .22]); P.elbows(p, [1, -.2, -.6]); },
  szafka(p, t) { P.stand(p, t); const k = wave(t * 1.7); p[P.SP] = .12 + .12 * k; P.hands(p, [.16, 1.1 + .3 * k, .36], [-.16, 1.2 - .2 * k, .34]); },
  prysznic(p, t) { P.stand(p, t); const k = sin(t * 3); P.hands(p, [.1, 1.62 + .03 * k, .04], [-.1, 1.62 - .03 * k, .04]); P.elbows(p, [.8, .3, .8]); p[P.HEP] = -.15; },
  pije(p, t) { P.stand(p, t); const k = min(1, max(0, sin(t * 1.5) * 1.5 + .4)); P.hand(p, -1, [-.06, lerp(1.1, 1.5, k), lerp(.34, .16, k)]); p[P.HEP] = -.18 * k; },
  stoi(p, t) { P.stand(p, t); },
  lada(p, t) { P.stand(p, t); p[P.SP] = .1; P.hands(p, [.16, 1.0 + .01 * sin(t * 15), .3], [-.16, 1.0 + .01 * sin(t * 12), .3]); p[P.HEP] = .1 * sin(t * .7) + .1; },
};

/* ---------- katalog ---------- */
// kind: cardio | sila | strefa | baza | wystroj | uslugi ; use = pozycje klientów
const I = (id, name, cat, price, w, d, o = {}) => ({ id, name, cat, price, w, d, model: id, power: 0, sat: 0, ...o });
export const CATS = [['baza', 'Podstawy'], ['cardio', 'Cardio'], ['sila', 'Siła'], ['strefa', 'Trening'], ['uslugi', 'Usługi'], ['wystroj', 'Wystrój']];
export const ITEMS = [
  I('wejscie', 'Wejście', 'baza', 3500, 2, .5, { wall: true, one: true, info: 'Szklane drzwi od ulicy. Stawiasz je w ścianie frontowej.' }),
  I('recepcja', 'Recepcja', 'baza', 2900, 3, 2, { info: 'Tu klienci kupują wejścia. Potrzebuje recepcjonisty.', use: [{ acc: [0, 1.25], at: [0, 1.0], ry: PI, pose: 'lada' }], staff: { at: [0, -.4], ry: 0 } }),
  I('bramki', 'Bramki wejściowe', 'baza', 4200, 2.5, 1.5, { info: 'Wpuszczają tylko tych, którzy zapłacili.' }),
  I('szatnia', 'Szatnia', 'baza', 7800, 5, 4, { sat: 0, info: '42 szafki i ławka. Mieści 8 osób naraz.', room: 1, spots: [[-1.7, 0], [1.7, 0], [-.8, -.9], [0, -.9], [.8, -.9], [-.8, .9], [.8, .9], [1.6, -.7]] }),
  I('lazienka', 'Prysznice i WC', 'baza', 6900, 4, 3, { info: 'Prysznic po treningu mocno podnosi zadowolenie.', room: 1 }),
  I('bieznia', 'Bieżnia', 'cardio', 3200, 1, 2, { power: 14, use: [{ acc: [0, -1.25], pose: 'bieznia' }], info: 'Najpopularniejszy sprzęt cardio.' }),
  I('rower', 'Rower spinningowy', 'cardio', 1500, 1, 1.5, { power: 2, use: [{ acc: [-.75, -.25], pose: 'rower' }], info: 'Tani i lubiany. Mało się psuje.' }),
  I('orbitrek', 'Orbitrek', 'cardio', 2600, 1, 2, { power: 6, use: [{ acc: [0, -1.25], pose: 'orbitrek' }], info: 'Łagodny dla stawów.' }),
  I('wioslarz', 'Wioślarz', 'cardio', 2100, 1, 2.5, { power: 2, use: [{ acc: [-.75, -.25], pose: 'wioslarz' }], info: 'Trening całego ciała.' }),
  I('lawka', 'Ławka ze sztangą', 'sila', 1900, 2.5, 1.5, { use: [{ acc: [.75, 1.0], pose: 'lawka' }], info: 'Bez niej nie ma siłowni.' }),
  I('klatka', 'Klatka do przysiadów', 'sila', 4400, 2.5, 1.5, { use: [{ acc: [0, 1.0], pose: 'klatka' }], info: 'Stojak 2,3 m z asekuracją.' }),
  I('suwnica', 'Suwnica na nogi', 'sila', 3900, 1.5, 2.5, { use: [{ acc: [-1, -.25], pose: 'suwnica' }], info: 'Bezpieczny trening nóg.' }),
  I('wyciag', 'Wyciąg pionowy', 'sila', 3300, 1.5, 1.5, { use: [{ acc: [0, -1], pose: 'wyciag' }], info: 'Plecy i biceps.' }),
  I('brama', 'Brama z linkami', 'sila', 5200, 3, 1, { use: [{ acc: [0, -.75], pose: 'brama' }], info: 'Dwa stosy ciężarów, dziesiątki ćwiczeń.' }),
  I('hantle', 'Stojak z hantlami', 'sila', 2400, 2, 1.5, { use: [{ acc: [0, -1], pose: 'hantle' }], info: '24 hantle, od 5 do 40 kg.' }),
  I('mata', 'Mata do ćwiczeń', 'strefa', 260, 1.5, 2, { use: [{ acc: [0, -1.25], pose: 'mata' }], info: 'Brzuszki, pompki i rozciąganie.' }),
  I('worek', 'Worek bokserski', 'strefa', 1300, 1.5, 2, { use: [{ acc: [0, -1.25], pose: 'worek' }], info: 'Świetny na stres.' }),
  I('bar', 'Bar proteinowy', 'uslugi', 5600, 2.5, 2, { power: 8, use: [{ acc: [0, 1.25], at: [.35, 1.05], ry: PI, pose: 'pije', kind: 'shop', gain: 19 }], info: 'Klienci kupują szejki po treningu (19 zł).' }),
  I('automat', 'Automat z napojami', 'uslugi', 2200, 1, 1, { power: 6, use: [{ acc: [0, .75], at: [0, .8], ry: PI, pose: 'pije', kind: 'shop', gain: 7 }], info: 'Mały zarobek bez obsługi (7 zł).' }),
  I('woda', 'Dystrybutor wody', 'uslugi', 480, .5, .5, { power: 1, use: [{ acc: [0, .5], at: [0, .55], ry: PI, pose: 'pije', kind: 'water' }], info: 'Darmowa woda cieszy każdego.' }),
  I('biurko', 'Biurko programisty', 'uslugi', 1100, 1.5, 1.5, { power: 3, info: 'Stanowisko dla programisty. Bez niego nie pracuje.', staff: { at: [0, 0], ry: 0, acc: [0, -1] } }),
  I('sofa', 'Sofa', 'wystroj', 850, 2, 1, { sat: 1.5, use: [{ acc: [0, .75], pose: 'sofa', kind: 'rest' }], info: 'Miejsce na chwilę odpoczynku.' }),
  I('lustro', 'Lustro', 'wystroj', 420, 2, .5, { sat: 1.5, info: 'Klienci lubią patrzeć na postępy.' }),
  I('telewizor', 'Telewizor', 'wystroj', 1400, 1.5, .5, { sat: 2, power: 3, info: 'Mecz w trakcie cardio.' }),
  I('roslina', 'Roślina', 'wystroj', 180, .5, .5, { sat: 1, info: 'Monstera w białej donicy.' }),
  I('scianka', 'Szklana ścianka', 'wystroj', 380, 2, .5, { sat: .3, info: 'Dzieli salę, nie zabiera światła.' }),
];
export const BYID = Object.fromEntries(ITEMS.map(i => [i.id, i]));
export const TRAIN = ITEMS.filter(i => i.use && !i.use[0].kind && i.id !== 'recepcja');
export { poses };
export function buildTemplates() {
  const out = {};
  for (const it of ITEMS) { const k = new Kit(); models[it.model](k); out[it.id] = k.done(); }
  return out;
}
/** Które komórki 0,5 m (lokalnie) są zajęte dla chodzących. */
export function blocks(it, x, z) {
  if (it.id === 'szatnia') return !(abs(x) < 2 && abs(z) < 1.5) && !(abs(x) < .5 && z > 0) || (abs(x) < 1 && abs(z) < .5 && abs(z) < .3);
  if (it.id === 'lazienka') return !(abs(x) < 1.5 && z > -.5 && z < 1) && !(abs(x) < .5 && z > 0);
  if (it.id === 'wejscie') return false;
  return true;
}

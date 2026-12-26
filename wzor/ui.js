// Interfejs: pasek, panele, podgląd strony i aplikacji.
import { ITEMS, BYID, CATS, TRAIN } from './items.js';
import { ROLES, FEATS, SECTIONS, GOALS, zl, pl, Sim } from './sim.js';
import { HALLS, FLOORS } from './world.js';
const $ = id => document.getElementById(id), { round, min, max, floor, random } = Math;
export const esc = s => String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
export const COLORS = ['#d4281d', '#1f56c4', '#0f7f58', '#c2500c', '#7a2fb8', '#0b7285', '#33383d'];
const stars = n => `<span class="stars" aria-label="${n} na 5">${'★'.repeat(n)}<s>${'★'.repeat(5 - n)}</s></span>`, dec = n => n.toFixed(1).replace('.', ',');
const slug = s => s.toLowerCase().replace(/ł/g, 'l').normalize('NFD').replace(/[^a-z0-9]+/g, '') || 'silownia';
const TABS = [['opinie', 'Opinie'], ['kadry', 'Pracownicy'], ['aplikacje', 'Aplikacje'], ['strona', 'Strona WWW'], ['finanse', 'Finanse'], ['lokal', 'Lokal'], ['menu', 'Menu']];
const BUGS = [
  ['Aplikacja pokazuje „undefined zł” zamiast ceny.', 'const pass = { price: 89 };\nshow(pass.cena + " zł");', ['show(pass.price + " zł");', 'show(pass + " zł");', 'show(price.pass + " zł");'], 0],
  ['Licznik powtórzeń nigdy się nie kończy.', 'let i = 0;\nwhile (i < 10) {\n  countRep();\n}', ['Zmień < na >', 'Dodaj i++ w pętli', 'Usuń let'], 1],
  ['Ostatni trening z listy znika.', 'for (let i = 0; i < list.length - 1; i++)\n  draw(list[i]);', ['i <= list.length', 'i < list.length', 'i > list.length'], 1],
  ['Każdy może wejść bez karnetu.', 'if (user.hasPass = true) openGate();', ['if (user.hasPass) openGate();', 'if (true) openGate();', 'openGate();'], 0],
  ['Suma kalorii to „200300” zamiast 500.', 'const sum = "200" + "300";', ['"200" - "300"', '"200" * "300"', 'Number("200") + Number("300")'], 2],
  ['Ranking pokazuje najsłabszych na górze.', 'users.sort((a, b) => a.score - b.score);', ['b.score - a.score', 'a.score + b.score', 'a.name - b.name'], 0],
  ['Apka pada, gdy użytkownik nie ma trenera.', 'show(user.trainer.name);', ['show(trainer);', 'show(user.trainer?.name ?? "brak");', 'show(user.name.trainer);'], 1],
  ['Powiadomienie wysyła się tysiąc razy na sekundę.', 'setInterval(sendPush, 1);', ['setInterval(sendPush, 0);', 'setTimeout(sendPush, dayInMs);', 'sendPush(); sendPush();'], 1],
];

export class UI {
  constructor(g) {
    this.g = g; this.cat = 'baza'; this.tab = null; this.appI = 0; this.appTab = null;
    $('rail').innerHTML = TABS.map(([i, n]) => `<button data-t="${i}">${n}<em hidden></em></button>`).join('') + '<button id="wbtn" title="Klawisz V">Wejdź do środka</button>';
    $('rail').onclick = e => { const b = e.target.closest('button'); if (!b) return; if (b.id === 'wbtn') g.toggleWalk(); else this.show(this.tab === b.dataset.t ? null : b.dataset.t); };
    $('cats').innerHTML = CATS.map(([i, n]) => `<button data-c="${i}">${n}</button>`).join(''); $('cats').onclick = e => { const c = e.target.dataset.c; if (c) { this.cat = c; this.shelf(); } };
    $('shelf').onclick = e => { const b = e.target.closest('button'); if (b) g.startPlace(b.dataset.i); }; $('shelf').onwheel = e => { $('shelf').scrollLeft += e.deltaY; };
    $('speed').onclick = e => { const s = e.target.dataset.s; if (s != null) g.setSpeed(+s); };
    $('open').onclick = () => this.toggleOpen(); $('goal').onclick = () => { const h = GOALS[this.S.goal]?.[3]; if (!h) return; if (h === '#open') this.toggleOpen(); else if (h[0] === '#') this.show(h.slice(1)); else { this.cat = h; this.shelf(); } };
    $('panel').addEventListener('click', e => this.click(e)); $('panel').addEventListener('input', e => this.input(e)); $('panel').addEventListener('change', e => { if (e.target.dataset.re) this.refresh(); });
  }
  get S() { return this.g.sim.S; }
  toggleOpen() { const s = this.g.sim, m = s.canOpen(); if (!this.S.open && m.length) return this.toast('Do otwarcia brakuje: ' + m.join(', ') + '.', 'bad'); this.S.open = !this.S.open; if (this.S.open) { if (!this.g.sim.speed) this.g.setSpeed(1); this.toast('Siłownia otwarta. Pierwsi klienci są w drodze!', 'good'); this.sound('good'); } this.hud(true); }
  /* --- stałe elementy --- */
  shelf() { for (const b of $('cats').children) b.classList.toggle('on', b.dataset.c === this.cat); $('shelf').innerHTML = ITEMS.filter(i => i.cat === this.cat).map(i => `<button data-i="${i.id}" title="${i.info}" class="${this.S.money < i.price ? 'no' : ''} ${this.g.ghost?.d.id === i.id ? 'on' : ''}"><img src="${this.g.thumbs[i.id]}" alt=""><b>${i.name}</b><span>${zl(i.price)}</span></button>`).join(''); this._m = this.S.money; }
  hud(force) {
    const S = this.S, t = `${floor(S.min / 60)}:${String(floor(S.min % 60 / 5) * 5).padStart(2, '0')}`; $('gname').textContent = S.name; $('money').textContent = zl(S.money); $('day').textContent = 'Dzień ' + S.day; $('time').textContent = t;
    for (const b of $('speed').children) b.classList.toggle('on', +b.dataset.s === this.g.sim.speed); $('open').textContent = S.open ? 'Zamknij' : 'Otwórz siłownię'; $('open').className = S.open ? '' : 'pri';
    const inn = this.g.sim.people.filter(a => a.kind === 'client' && a.z < 0).length; $('stats').innerHTML = `<span>Ocena <b>${dec(S.rating)}</b></span><span>W środku <b>${inn}</b></span><span>Karnety <b>${S.members}</b></span><span>Czystość <b>${round(this.g.sim.clean())}%</b></span>`;
    const g = GOALS[S.goal], h = g ? `<small>Zadanie ${S.goal + 1} z ${GOALS.length}, nagroda ${zl(g[2])}</small><b>${g[0]}</b><i><i style="width:${S.goal / GOALS.length * 100}%"></i></i>` : `<b>Wszystkie zadania zrobione!</b><small>Graj dalej bez limitu.</small>`; if (h !== this._gh) $('goal').innerHTML = this._gh = h;
    const em = $('rail').querySelector('[data-t=opinie] em'); em.hidden = !S.unread; em.textContent = S.unread; if (force || abs(this._m - S.money) > 1 && this._ms !== this.afford()) { this._ms = this.afford(); const x = $('shelf').scrollLeft; this.shelf(); $('shelf').scrollLeft = x; }
    if (['aplikacje'].includes(this.tab) && this.S.apps.length) this.devBars();
  }
  afford() { return ITEMS.map(i => this.S.money >= i.price ? 1 : 0).join(''); }
  money(v) { const m = $('money'); m.className = v > 0 ? 'up' : 'dn'; clearTimeout(this._mt); this._mt = setTimeout(() => m.className = '', 600); if (v > 0) this.sound('coin'); }
  toast(t, k = '') { const d = document.createElement('div'); d.className = k; d.textContent = t; $('toasts').append(d); while ($('toasts').children.length > 4) $('toasts').firstChild.remove(); setTimeout(() => d.remove(), 4200); }
  sound(n) {
    if (this.g.mute) return; const T = performance.now(); if (n === 'coin' && T - (this._sc || 0) < 260) return; this._sc = T;
    try { const c = this.ac ||= new AudioContext(), p = (f, t, d, v, ty = 'sine') => { const o = c.createOscillator(), g = c.createGain(); o.type = ty; o.frequency.value = f; g.gain.setValueAtTime(v, c.currentTime + t); g.gain.exponentialRampToValueAtTime(.0001, c.currentTime + t + d); o.connect(g).connect(c.destination); o.start(c.currentTime + t); o.stop(c.currentTime + t + d); };
      if (n === 'coin') { p(1250, 0, .09, .025); p(1880, .05, .16, .022); } else if (n === 'place') { p(110, 0, .16, .22, 'triangle'); p(65, .02, .2, .2); } else if (n === 'good') [523, 659, 784].forEach((f, i) => p(f, i * .09, .28, .05, 'triangle')); else if (n === 'bad') { p(210, 0, .2, .06, 'square'); p(150, .12, .26, .05, 'square'); } } catch { }
  }
  review() { if (this.tab === 'opinie') this.refresh(); } goal(g) { this.toast(`Zadanie wykonane: ${g[0]}. Nagroda ${zl(g[2])}.`, 'good'); this.sound('good'); this.hud(true); } save() { this.g.save(); }
  hint(t, bad) { $('hint').textContent = t || ''; $('hint').className = bad ? 'bad' : ''; }
  modal(h, on) { $('modal').innerHTML = `<div class="dlg" role="dialog">${h}</div>`; $('modal').onclick = e => { const b = e.target.closest('[data-m]'); if (b) on(b.dataset.m); }; $('modal').querySelector('button')?.focus(); } close() { $('modal').innerHTML = ''; }
  dayEnd(r) {
    const v = Object.entries(r.t).filter(([k, x]) => k !== 'goscie' && round(x)), sum = v.reduce((s, [, x]) => s + x, 0), sp = this.g.sim.speed; this.g.setSpeed(0);
    this.modal(`<h1>Koniec dnia ${r.day}</h1><p>${pl(r.t.goscie || 0, 'wizyta', 'wizyty', 'wizyt')}, ${pl(r.members, 'karnet', 'karnety', 'karnetów')}, ocena ${dec(r.rating)}.</p><table>${v.sort((a, b) => b[1] - a[1]).map(([k, x]) => `<tr><td>${k[0].toUpperCase() + k.slice(1)}</td><td class="${x > 0 ? 'pos' : 'neg'}">${x > 0 ? '+' : ''}${zl(x)}</td></tr>`).join('')}<tr><th>Razem</th><th class="${sum >= 0 ? 'pos' : 'neg'}">${sum > 0 ? '+' : ''}${zl(sum)}</th></tr></table>${this.S.money < 0 ? '<p class="neg">Jesteś na minusie. W panelu Finanse możesz wziąć kredyt.</p>' : ''}<div class="bt"><button class="pri" data-m="1">Zacznij dzień ${r.day + 1}</button></div>`, () => { this.close(); this.g.setSpeed(sp || 1); }); this.refresh(); this.hud(true);
  }
  /* --- karty --- */
  card(h) { $('card').hidden = !h; if (h) $('card').innerHTML = '<button class="x" data-a="x" aria-label="Zamknij">×</button>' + h; }
  /* --- panele --- */
  show(t) { this.tab = t; for (const b of $('rail').children) b.classList.toggle('on', b.dataset.t === t && !!t); $('panel').hidden = !t; if (t === 'opinie') this.S.unread = 0; if (t) { $('panel').classList.toggle('wide', t === 'aplikacje' || t === 'strona'); this.refresh(); } }
  refresh(only) { const t = this.tab; if (!t || (only && only !== t)) return; const b = $('panel').querySelector('.body'), y = b?.scrollTop || 0; $('panel').innerHTML = `<h2>${TABS.find(x => x[0] === t)[1]}<button class="x" data-a="close" aria-label="Zamknij">×</button></h2><div class="body">${this['p_' + t]()}</div>`; $('panel').querySelector('.body').scrollTop = y; if (t === 'opinie') this.S.unread = 0; }
  p_opinie() {
    const S = this.S, n = S.reviews.length; if (!n) return '<p>Nie ma jeszcze opinii. Klienci napiszą je po treningu, gdy otworzysz siłownię.</p>';
    const src = { mapa: 'z mapy', strona: 'ze strony', aplikacja: 'z aplikacji' };
    return `<div class="big"><b>${dec(S.rating)}</b><div class="bars">${[5, 4, 3, 2, 1].map(s => `<div>${s}<i><i style="width:${S.reviews.filter(r => r.st === s).length / n * 100}%;height:8px"></i></i></div>`).join('')}</div></div>` + S.reviews.map(r => `<div class="rev"><header><b>${esc(r.n)}</b>${stars(r.st)}<small>dzień ${r.day}, ${src[r.src]}</small></header><p>${esc(r.tx)}</p>${r.rep ? `<em>Twoja odpowiedź: ${r.rep === 2 ? 'Zapraszamy na darmowy trening!' : r.st > 3 && !r.up ? 'Dziękujemy, do zobaczenia!' : 'Przepraszamy, poprawimy to.'}</em>` : `<div class="bt"><button data-a="rep" data-v="1" data-i="${r.id}">${r.st > 3 ? 'Podziękuj' : 'Przeproś'}</button>${r.st < 4 ? `<button data-a="rep" data-v="2" data-i="${r.id}">Zaproś za darmo (60 zł)</button>` : ''}</div>`}</div>`).join('');
  }
  p_kadry() {
    const S = this.S, sk = n => `<span class="stars" aria-label="umiejętności ${n} na 5">${'●'.repeat(n)}<s>${'●'.repeat(5 - n)}</s></span>`;
    return `<p>Pensje: ${zl(S.staff.reduce((s, e) => s + e.pay, 0))} dziennie.</p>` + (S.staff.length ? S.staff.map(e => `<div class="row"><div><b>${e.name}</b> ${sk(e.skill)}<small>${ROLES[e.role].n}, ${zl(e.pay)} za dzień</small></div><button class="bad" data-a="fire" data-i="${e.id}">Zwolnij</button></div>`).join('') : '<p>Pracujesz na razie bez zespołu.</p>') + Object.entries(ROLES).map(([k, r]) => `<h3>${r.n}</h3><p>${r.d}</p>` + (S.cand.filter(c => c.role === k).map(c => `<div class="row"><div><b>${c.name}</b> ${sk(c.skill)}<small>${zl(c.pay)} za dzień</small></div><button class="pri" data-a="hire" data-i="${c.id}">Zatrudnij</button></div>`).join('') || '<p>Nowi kandydaci zgłoszą się jutro.</p>')).join('');
  }
  p_finanse() {
    const S = this.S, m = this.g.sim.marketing(), pc = v => '+' + round(v * 100) + '%', T = Object.entries(S.today).filter(([k, v]) => k !== 'goscie' && round(v));
    return `<label for="pr">Wejście jednorazowe: <b id="prv">${zl(S.price)}</b></label><input id="pr" type="range" min="10" max="90" step="1" value="${S.price}" data-n="price"><p id="prh">${this.priceHint()}</p><label for="ps">Karnet na 7 dni: <b id="psv">${zl(S.pass)}</b></label><input id="ps" type="range" min="39" max="229" step="5" value="${S.pass}" data-n="pass">
    <h3>Dzisiaj</h3><table>${T.map(([k, x]) => `<tr><td>${k[0].toUpperCase() + k.slice(1)}</td><td class="${x > 0 ? 'pos' : 'neg'}">${x > 0 ? '+' : ''}${zl(x)}</td></tr>`).join('') || '<tr><td>Brak operacji</td><td></td></tr>'}</table>
    <h3>Skąd biorą się klienci</h3><table><tr><td>Strona WWW</td><td>${pc(m.site)}</td></tr><tr><td>Aplikacje</td><td>${pc(m.app)}</td></tr><tr><td>Reklama ${S.ads ? `(jeszcze ${pl(S.ads, 'dzień', 'dni', 'dni')})` : ''}</td><td>${pc(m.ads)}</td></tr></table><div class="row"><div><b>Kampania reklamowa</b><small>Przez 3 dni o połowę więcej klientów</small></div><button data-a="ads" ${S.ads ? 'disabled' : ''}>Kup za ${zl(1500)}</button></div>
    <div class="row"><div><b>Kredyt</b><small>${S.loan > 0 ? 'Do spłaty ' + zl(S.loan) : 'Dostajesz 10 000 zł, spłacasz 11 500 zł w 10 dni'}</small></div><button data-a="loan" ${S.loan > 0 ? 'disabled' : ''}>Weź kredyt</button></div>
    ${S.hist.length ? `<h3>Ostatnie dni</h3><table><tr><th>Dzień</th><th>Karnety</th><th>Wynik</th></tr>${S.hist.slice(-7).reverse().map(h => { const s = Object.entries(h.t).reduce((a, [k, v]) => k === 'goscie' ? a : a + v, 0); return `<tr><td>${h.day}</td><td>${h.members}</td><td class="${s >= 0 ? 'pos' : 'neg'}">${zl(s)}</td></tr>`; }).join('')}</table>` : ''}`;
  }
  priceHint() { const v = this.g.sim.value(), p = this.S.price; return p > v * 1.3 ? 'Większość klientów uzna, że to za drogo.' : p > v ? 'Trochę powyżej tego, ile klienci chcą płacić.' : p < v * .72 ? 'Bardzo tanio. Klienci to docenią.' : 'Uczciwa cena za to, co oferujesz.'; }
  p_lokal() {
    const S = this.S, n = HALLS[S.level + 1], h = HALLS[S.level]; return `<label for="gn">Nazwa siłowni</label><input id="gn" type="text" maxlength="22" value="${esc(S.name)}" data-n="name"><label>Kolor firmowy</label>${this.sw(S.color, 'gcol')}
    <h3>Hala ${h.w} × ${h.d} m</h3>${n ? `<div class="row"><div><b>Powiększ do ${n.w} × ${n.d} m</b><small>Czynsz wzrośnie do ${zl(n.rent)} dziennie</small></div><button class="pri" data-a="grow">${zl(n.price)}</button></div>` : '<p>Masz największą halę.</p>'}
    <h3>Podłoga</h3>${Object.entries(FLOORS).map(([k, [nm, c]]) => `<div class="row"><div><b>${nm}</b></div><button data-a="floor" data-v="${k}" ${S.floor === k ? 'disabled' : ''}>${S.floor === k ? 'Położona' : c ? zl(c) : 'Za darmo'}</button></div>`).join('')}`;
  }
  sw(c, a) { return `<div class="sw">${COLORS.map(x => `<button data-a="${a}" data-v="${x}" class="${x === c ? 'on' : ''}" style="background:${x}" aria-label="Kolor ${x}"></button>`).join('')}</div>`; }
  p_menu() { const q = this.g.w.quality; return `<h3>Jakość grafiki</h3><div class="seg">${['Niska', 'Średnia', 'Wysoka'].map((n, i) => `<button data-a="q" data-v="${i}" class="${q === i ? 'on' : ''}">${n}</button>`).join('')}</div><p>Gdy gra się zacina, wybierz niższą.</p><label class="ck"><input type="checkbox" id="snd" data-n="snd" ${this.g.mute ? '' : 'checked'}>Dźwięki</label><h3>Sterowanie</h3><table>${[['Przesuwanie kamery', 'WASD lub lewy przycisk myszy'], ['Obrót kamery', 'prawy przycisk lub Q, E'], ['Przybliżenie', 'kółko myszy'], ['Obrót obiektu', 'R'], ['Anulowanie', 'Esc'], ['Wejście do środka', 'V'], ['Pauza', 'spacja']].map(r => `<tr><td>${r[0]}</td><td>${r[1]}</td></tr>`).join('')}</table><div class="row"><div></div><button data-a="save">Zapisz grę</button><button class="bad" data-a="new">Nowa gra</button></div><p>Gra zapisuje się sama.</p>`; }
  /* --- strona WWW --- */
  p_strona() {
    const s = this.S.site, sc = round(this.g.sim.siteScore() * 100);
    return `<div class="two"><div><p>${s.pub ? `Strona działa. Jakość ${sc}%, ${pl(s.visits, 'odwiedziny', 'odwiedziny', 'odwiedzin')} łącznie.` : 'Zbuduj stronę i opublikuj ją. Im lepsza, tym więcej klientów.'}</p>${s.pub ? `<div class="meter"><i style="width:${sc}%"></i></div>` : ''}
    <label>Wygląd</label><div class="seg">${['Klasyczny', 'Ciemny', 'Miękki'].map((n, i) => `<button data-a="tpl" data-v="${i}" class="${s.tpl === i ? 'on' : ''}">${n}</button>`).join('')}</div><label for="sh">Nagłówek</label><input id="sh" type="text" maxlength="46" value="${esc(s.head)}" data-n="head"><label for="sd">Opis</label><textarea id="sd" maxlength="180" data-n="desc">${esc(s.desc)}</textarea><label>Kolor</label>${this.sw(s.color, 'scol')}
    <label>Zdjęcie</label><button data-a="photo">${s.photo ? 'Zrób nowe zdjęcie siłowni' : 'Zrób zdjęcie siłowni'}</button><p>Użyje tego, co widzisz teraz w grze.</p><label>Sekcje</label>${Object.entries(SECTIONS).map(([k, n]) => `<label class="ck"><input type="checkbox" id="s_${k}" data-sec="${k}" ${s.sec[k] ? 'checked' : ''}>${n}</label>`).join('')}
    ${s.pub ? '<p>Zmiany widać od razu.</p>' : `<button class="pri" data-a="pub" style="margin-top:12px">Opublikuj za ${zl(900)}</button>`}</div><div id="web">${this.web()}</div></div>`;
  }
  web() {
    const S = this.S, s = S.site, on = s.sec, sim = this.g.sim, cnt = {}; for (const o of sim.items) if (TRAIN.includes(o.def)) cnt[o.def.name] = (cnt[o.def.name] || 0) + 1; const good = S.reviews.filter(r => r.st > 3).slice(0, 3);
    return `<div class="web t${s.tpl}" style="--w:${s.color}"><div class="url"><span>www.${slug(S.name)}.example</span></div><div class="pg"><div class="hero" style="${s.photo ? `background-image:url(${s.photo})` : ''}"><nav><b>${esc(S.name)}</b>${on.cennik ? '<span>Cennik</span>' : ''}${on.zespol ? '<span>Zespół</span>' : ''}${on.opinie ? '<span>Opinie</span>' : ''}</nav><h1>${esc(s.head)}</h1><p>${esc(s.desc)}</p><span class="cta">${on.zapisy ? 'Kup karnet' : 'Odwiedź nas'}</span></div>
    ${on.cennik ? `<section><h2>Cennik</h2><div class="gr3"><div><b>${zl(S.price)}</b>jedno wejście</div><div><b>${zl(S.pass)}</b>karnet na 7 dni</div></div></section>` : ''}${on.sprzet ? `<section><h2>Sprzęt</h2><div class="gr3">${Object.entries(cnt).map(([n, c]) => `<div><b>${c}</b>${n}</div>`).join('') || '<div>Wkrótce</div>'}</div></section>` : ''}${on.zespol ? `<section><h2>Zespół</h2><div class="gr3">${S.staff.map(e => `<div><b>${e.name}</b>${ROLES[e.role].n}</div>`).join('') || '<div>Szukamy ludzi!</div>'}</div></section>` : ''}${on.opinie ? `<section><h2>Opinie</h2>${good.map(r => `<p>${stars(r.st)} „${esc(r.tx)}” ${esc(r.n)}</p>`).join('') || '<p>Czekamy na pierwsze opinie.</p>'}</section>` : ''}${on.godziny ? '<section><h2>Godziny otwarcia</h2>Codziennie od 6:00 do 22:00</section>' : ''}${on.zapisy ? `<section><h2>Karnet online</h2><span class="cta">Kup za ${zl(S.pass)}</span></section>` : ''}<section>© ${esc(S.name)}</section></div></div>`;
  }
  /* --- aplikacje --- */
  p_aplikacje() {
    const S = this.S, a = S.apps[this.appI], prog = this.g.sim.people.filter(x => x.emp?.role === 'programista' && x.ready).length;
    const tabs = `<div class="row" style="border:0">${S.apps.map((x, i) => `<button data-a="apick" data-i="${i}" class="${i === this.appI ? 'pri' : ''}">${esc(x.name)}</button>`).join('')}${S.apps.length < 3 ? `<button data-a="anew">Nowa aplikacja (${zl(500)})</button>` : ''}</div>`; if (!a) return `<p>Stwórz aplikację dla klientów. Wybierasz nazwę, kolor i funkcje, a kod piszą programiści. Możesz też pomagać im samodzielnie, naprawiając błędy.</p>${tabs}`;
    const done = Object.values(a.feats).filter(v => v >= 1).length; return `${tabs}<div class="two ph"><div><label for="an">Nazwa</label><input id="an" type="text" maxlength="16" value="${esc(a.name)}" data-n="aname"><label>Kolor</label>${this.sw(a.color, 'acol')}
    <h3>${a.rel ? `W sklepie: ocena ${dec(this.g.sim.appRating(a))}, ${pl(a.dl, 'pobranie', 'pobrania', 'pobrań')}` : 'Jeszcze niewydana'}</h3><p>${prog ? `Pracuje nad nią ${pl(prog, 'programista', 'programistów', 'programistów')}.` : 'Nikt nie pisze kodu. Zatrudnij programistę i postaw biurko albo koduj sam.'} Znane błędy: <b id="abug">${a.bugs}</b>.</p>
    <div style="display:flex;gap:8px"><button data-a="bug">Napraw błąd w kodzie</button>${a.rel ? '' : `<button class="pri" data-a="arel" ${done ? '' : 'disabled'}>Wydaj aplikację</button>`}</div><h3>Funkcje</h3>${Object.entries(FEATS).map(([k, f]) => { const v = a.feats[k]; return `<div class="row"><div><b>${f.n}</b><small>${f.d}</small>${v != null && v < 1 ? `<div class="meter"><i data-f="${k}" style="width:${v * 100}%"></i></div>` : ''}</div>${v == null ? `<button data-a="feat" data-v="${k}">${zl(f.c)}</button>` : v >= 1 ? '<b class="pos">Gotowe</b>' : '<span>W pracy</span>'}</div>`; }).join('')}</div><div id="ph">${this.phone(a)}</div></div>`;
  }
  devBars() { const a = this.S.apps[this.appI]; if (!a) return; for (const i of $('panel').querySelectorAll('[data-f]')) i.style.width = (a.feats[i.dataset.f] || 0) * 100 + '%'; const b = $('abug'); if (b) b.textContent = a.bugs; }
  phone(a) {
    const S = this.S, F = { qr: 'Karnet', plany: 'Plany', rez: 'Rezerwacje', push: 'Nowości', wyzwania: 'Ranking', dieta: 'Dieta', sklep: 'Sklep' }, ks = Object.keys(F).filter(k => a.feats[k] >= 1), t = ks.includes(this.appTab) ? this.appTab : ks[0]; const it = (x, y) => `<div class="it"><span>${x}</span><b>${y}</b></div>`;
    const sim = this.g.sim, B = { qr: () => `<h4>Twój karnet</h4><div class="qr">${Array.from({ length: 225 }, (_, i) => { const x = i % 15, y = floor(i / 15), c = (p, q) => { const d = max(Math.abs(x - p), Math.abs(y - q)); return d <= 3 ? (d === 2 ? 0 : 1) : -1; }; let v = max(c(3, 3), c(11, 3), c(3, 11)); if (v < 0) v = (x * 7 + y * 13 + x * y * 3) % 5 < 2 ? 1 : 0; return `<i class="${v ? '' : 'w'}"></i>`; }).join('')}</div>${it('Ważny jeszcze', '7 dni')}`, plany: () => '<h4>Dzisiaj: góra ciała</h4>' + it('Wyciskanie', '4 × 8') + it('Wyciąg pionowy', '4 × 10') + it('Hantle na biceps', '3 × 12') + it('Brzuszki', '3 × 20'), rez: () => '<h4>Zarezerwuj sprzęt</h4>' + ([...new Set(sim.items.filter(o => TRAIN.includes(o.def)).map(o => o.def.name))].slice(0, 6).map(n => { const l = sim.items.filter(o => o.def.name === n), f = l.filter(o => !o.busy && !o.data.broken).length; return it(n, f ? `wolne ${f} z ${l.length}` : 'zajęte'); }).join('') || 'Brak sprzętu'), push: () => '<h4>Nowości</h4>' + it('Jesteśmy otwarci do 22:00', '') + it(`Karnet tylko ${zl(S.pass)}`, '') + it('Weź znajomego na trening', ''), wyzwania: () => '<h4>Ranking tygodnia</h4>' + ['Kuba R.', 'Ola W.', 'Marek T.', 'Iga N.'].map((n, i) => it(`${i + 1}. ${n}`, 480 - i * 65 + ' pkt')).join(''), dieta: () => '<h4>Dziś 1 640 z 2 300 kcal</h4><div class="meter"><i style="width:71%;background:var(--w)"></i></div><br>' + it('Owsianka', '420 kcal') + it('Kurczak z ryżem', '680 kcal') + it('Szejk', '240 kcal') + it('Jabłka', '300 kcal'), sklep: () => '<h4>Sklep</h4>' + it('Białko waniliowe', zl(119)) + it('Kreatyna', zl(69)) + it('Bidon z logo', zl(35)) + it('Ręcznik', zl(45)) };
    return `<div class="phone" style="--w:${a.color}"><div class="sc"><div class="sb"><span>9:41</span><span>5G</span></div><div class="hd"><b>${esc(a.name)}</b>Cześć, dobrego treningu!</div><div class="bd">${t ? B[t]() : '<h4>Pusto</h4>Dodaj pierwszą funkcję. Zobaczysz ją tutaj, gdy będzie gotowa.'}</div><div class="tb">${ks.map(k => `<button data-a="atab" data-v="${k}" class="${k === t ? 'on' : ''}">${F[k]}</button>`).join('')}</div></div></div>`;
  }
  bugGame(a) {
    const i = floor(random() * BUGS.length), [t, code, ops, ok] = BUGS[i], o = ops.map((x, j) => [x, j]).sort(() => random() - .5); const sp = this.g.sim.speed; this.g.setSpeed(0); const end = () => { this.close(); this.g.setSpeed(sp); this.refresh(); };
    this.modal(`<h1>Napraw błąd</h1><p>${t}</p><pre>${esc(code)}</pre><div class="op">${o.map(([x, j]) => `<button data-m="${j}">${esc(x)}</button>`).join('')}</div><div class="bt"><button data-m="x">Wróć</button></div>`, m => { if (m === 'x') return end(); if (+m === ok) { if (a.bugs) a.bugs--; this.g.sim.code(5, a); this.toast('Dobrze! Kod działa, prace idą szybciej.', 'good'); this.sound('good'); end(); } else { this.toast('To nie to. Spróbuj następnym razem.', 'bad'); this.sound('bad'); if (random() < .3) a.bugs = min(9, a.bugs + 1); end(); } });
  }
  /* --- zdarzenia paneli --- */
  input(e) {
    const t = e.target, n = t.dataset.n, S = this.S, a = S.apps[this.appI]; if (t.dataset.sec) { S.site.sec[t.dataset.sec] = t.checked; $('web').innerHTML = this.web(); return; }
    if (n === 'price') { S.price = +t.value; $('prv').textContent = zl(S.price); $('prh').textContent = this.priceHint(); } else if (n === 'pass') { S.pass = +t.value; $('psv').textContent = zl(S.pass); } else if (n === 'head' || n === 'desc') { S.site[n] = t.value; $('web').innerHTML = this.web(); } else if (n === 'aname') { a.name = t.value || 'Aplikacja'; $('ph').innerHTML = this.phone(a); } else if (n === 'name') { S.name = t.value || 'Siłownia'; clearTimeout(this._nt); this._nt = setTimeout(() => this.g.sim.rebuildHall(), 500); } else if (n === 'snd') this.g.mute = !t.checked;
  }
  click(e) {
    const b = e.target.closest('[data-a]'); if (!b) return; const { a, v, i } = b.dataset, S = this.S, sim = this.g.sim, app = S.apps[this.appI];
    if (a === 'close') return this.show(null); if (a === 'rep') sim.reply(S.reviews.find(r => r.id == i), +v); if (a === 'hire') { if (!sim.door) return this.toast('Najpierw postaw wejście.', 'bad'); sim.hire(S.cand.find(c => c.id == i)); this.sound('good'); } if (a === 'fire') sim.fire(S.staff.find(c => c.id == i));
    if (a === 'ads' && sim.spend('marketing', 1500)) S.ads = 3; if (a === 'loan') { S.loan = 11500; sim.earn('kredyt', 10000); } if (a === 'gcol') { S.color = v; this.g.accent(v); for (const p of sim.people) if (p.emp && p.emp.role !== 'programista') p.p.u.uShirt.value.set(v); }
    if (a === 'grow') { const n = HALLS[S.level + 1]; if (sim.spend('rozbudowa', n.price)) { S.level++; sim.rebuildHall(); this.sound('good'); this.toast('Hala powiększona!', 'good'); } } if (a === 'floor' && sim.spend('rozbudowa', FLOORS[v][1])) { S.floor = v; sim.rebuildHall(); }
    if (a === 'q') this.g.quality(+v); if (a === 'save') { this.g.save(); this.toast('Zapisano.', 'good'); } if (a === 'new') return this.modal('<h1>Zacząć od nowa?</h1><p>Obecna siłownia zostanie usunięta. Tego nie da się cofnąć.</p><div class="bt"><button data-m="0">Wróć</button><button class="pri" data-m="1">Usuń i zacznij od nowa</button></div>', m => { this.close(); if (m === '1') this.g.restart(); });
    if (a === 'tpl') S.site.tpl = +v; if (a === 'scol') S.site.color = v; if (a === 'photo') { S.site.photo = this.g.photo(); this.toast('Zdjęcie dodane do strony.', 'good'); } if (a === 'pub' && sim.spend('strona', 900)) { S.site.pub = true; this.toast('Strona opublikowana!', 'good'); this.sound('good'); }
    if (a === 'anew' && sim.spend('aplikacje', 500)) { S.apps.push({ name: ['Fit w kieszeni', 'Mój trening', 'Dieta plus'][S.apps.length], color: COLORS[(S.apps.length * 2 + 1) % 7], feats: {}, bugs: 0, dl: 0, rel: false }); this.appI = S.apps.length - 1; } if (a === 'apick') this.appI = +i; if (a === 'acol') app.color = v; if (a === 'atab') { this.appTab = v; $('ph').innerHTML = this.phone(app); return; }
    if (a === 'feat' && sim.spend('aplikacje', FEATS[v].c)) { app.feats[v] = 0; this.appTab = v; } if (a === 'arel') { app.rel = true; app.dl = 10 + S.members; this.toast(`${app.name} jest już w sklepie!`, 'good'); this.sound('good'); } if (a === 'bug') return this.bugGame(app);
    this.refresh(); this.hud();
  }
}
const abs = Math.abs;

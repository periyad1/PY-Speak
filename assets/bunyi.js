'use strict';
// Latihan bunyi (pasangan minimal) dan skor mingguan. Dimuat sesudah aplikasi.js.
const BUNYI = [
  { k: 'th1', n: 'TH', c: ['think', 'berpikir'], p: [['think', 'sink'], ['thick', 'sick'], ['thank', 'sank'], ['mouth', 'mouse'], ['path', 'pass'], ['three', 'tree'], ['thin', 'tin']],
    d: ['Put the tip of your tongue lightly between your teeth and blow. No voice.', 'Letakkan ujung lidah tipis di antara gigi, lalu tiup. Tanpa getaran suara.'], s: 'I think three things are worth the effort.' },
  { k: 'th2', n: 'TH', c: ['they', 'mereka'], p: [['they', 'day'], ['those', 'doze'], ['then', 'den'], ['breathe', 'breeze'], ['clothing', 'closing']],
    d: ['Same tongue position as "think", but let your throat vibrate.', 'Posisi lidah sama seperti "think", tetapi tenggorokan ikut bergetar.'], s: 'They breathe more easily in this weather.' },
  { k: 'v', n: 'V / F', c: ['very', 'sangat'], p: [['van', 'fan'], ['vast', 'fast'], ['leave', 'leaf'], ['save', 'safe'], ['view', 'few'], ['prove', 'proof']],
    d: ['Upper teeth touch the lower lip for both. For V, add voice so the lip buzzes.', 'Gigi atas menyentuh bibir bawah untuk keduanya. Untuk V, tambahkan suara sampai bibir bergetar.'], s: 'We have a very valuable view of the river.' },
  { k: 'f', n: 'F / P', c: ['fast', 'cepat'], p: [['fast', 'past'], ['fool', 'pool'], ['coffee', 'copy'], ['fan', 'pan'], ['laugh', 'lap'], ['cough', 'cop']],
    d: ['For F, air keeps flowing through teeth and lip. For P, both lips close, then pop.', 'Untuk F, udara terus mengalir di antara gigi dan bibir. Untuk P, kedua bibir menutup lalu meletup.'], s: 'My first draft was finished before the final meeting.' },
  { k: 'z', n: 'Z / S', c: ['zoo', 'kebun binatang'], p: [['zip', 'sip'], ['prize', 'price'], ['eyes', 'ice'], ['peas', 'peace'], ['rise', 'rice'], ['lose', 'loose']],
    d: ['Hold your throat. Z must vibrate, S must not.', 'Pegang tenggorokanmu. Z harus bergetar, S tidak.'], s: 'His eyes closed as the prizes were given.' },
  { k: 'sh', n: 'SH / S', c: ['she', 'dia'], p: [['she', 'see'], ['ship', 'sip'], ['shoe', 'sue'], ['shine', 'sign'], ['shelf', 'self'], ['fashion', 'fasten']],
    d: ['Round your lips and pull the tongue back a little for SH.', 'Bulatkan bibir dan tarik lidah sedikit ke belakang untuk SH.'], s: 'She should show the shelf to the shop owner.' },
  { k: 'ii', n: 'EE / I', c: ['sheep', 'domba'], p: [['sheep', 'ship'], ['leave', 'live'], ['feel', 'fill'], ['seat', 'sit'], ['heat', 'hit'], ['cheap', 'chip']],
    d: ['EE is long with a smile. I is short and relaxed, not a short EE.', 'EE panjang dengan bibir tersenyum. I pendek dan santai, bukan EE yang dipendekkan.'], s: 'Please sit in this seat until you feel better.' },
  { k: 'ae', n: 'A / E', c: ['bad', 'buruk'], p: [['bad', 'bed'], ['sad', 'said'], ['man', 'men'], ['pan', 'pen'], ['sand', 'send'], ['had', 'head']],
    d: ['Open your jaw wider for the A in "bad" than for the E in "bed".', 'Buka rahang lebih lebar untuk A di "bad" daripada E di "bed".'], s: 'The man sat at the back and had a sandwich.' },
  { k: 'ed', n: '-ED', c: ['worked', 'bekerja (lampau)'], p: [['worked', 'work'], ['helped', 'help'], ['played', 'play'], ['tested', 'test'], ['needed', 'need'], ['showed', 'show']],
    d: ['Say T after voiceless sounds (worked), D after voiced sounds (played), and an extra syllable only after T or D (tested).', 'Ucapkan T setelah bunyi tak bersuara (worked), D setelah bunyi bersuara (played), dan suku kata tambahan hanya setelah T atau D (tested).'], s: 'We tested the sensor and it worked.' },
  { k: 'akhir', n: '-D / -T', c: ['road', 'jalan'], p: [['bad', 'bat'], ['road', 'wrote'], ['ride', 'right'], ['bag', 'back'], ['cab', 'cap'], ['code', 'coat']],
    d: ['Indonesian often drops the voice at the end of a word. Keep it, and make the vowel before D, G and B longer.', 'Bahasa Indonesia sering menghilangkan getaran di akhir kata. Pertahankan, dan panjangkan vokal sebelum D, G, dan B.'], s: 'The road was bad, so I had to ride slowly.' }
];
// Tulisan lain yang bunyinya sama; pengenal suara bebas memilih ejaan mana pun.
const SAMA = { three: ['3'], see: ['sea', 'c'], sue: ['su'], right: ['write', 'rite'], wrote: ['rote'], road: ['rode'], peace: ['piece'], sink: ['sync'], few: ['phew'], sign: ['sine'], need: ['knead'], leaf: ['leif'] };
const cocok = (w, h) => { const l = [w].concat(SAMA[w] || []); return AI.rata(h).split(' ').some(x => l.includes(x)); };
/** tepat = tebakan pertama; tertukar = HP mendengar pasangannya; hampir = ada di tebakan lain. */
function nilaiKata(w, lawan, l) {
  const a = l[0] || '', x = cocok(w, a), y = cocok(lawan, a);
  if (x && !y) return 'tepat';
  if (x && y) return AI.rata(a).split(' ').length === 1 ? 'tepat' : 'hampir'; // ejaan yang sama untuk keduanya
  if (y) return 'tertukar';
  return l.slice(1).some(z => cocok(w, z)) ? 'hampir' : 'lain';
}
// Satu kata pendek sering gagal dikenali, jadi diucapkan dalam frasa netral yang cocok untuk kedua kata.
const frasa = w => 'The word is ' + w;
let NB = baca('bunyi', {}); // { kunci: { u:[0..1 ucapan], d:[0/1 telinga] } }, 20 terakhir
function catatBunyi(k, j, n) { const o = NB[k] = NB[k] || { u: [], d: [] }; o[j] = o[j].concat(n).slice(-20); tulis('bunyi', NB); }
const rerata = l => l.length ? l.reduce((a, b) => a + b, 0) / l.length : 0;
const persen = (k, j) => NB[k] && NB[k][j].length >= 4 ? Math.round(rerata(NB[k][j]) * 100) : null;
const namaBunyi = b => `${b.n} <span class="redup" style="font-weight:400">${e(b.c[0])}</span>`;
function bunyiLemah() { return BUNYI.map(b => [b, persen(b.k, 'u')]).filter(x => x[1] != null && x[1] < 80).sort((a, b) => a[1] - b[1])[0]; }

LAYAR.bunyi = () => { const l = bunyiLemah();
  return `${kepala(t('Sounds', 'Bunyi'))}<p>${t('Ten sounds that Indonesian speakers often find difficult.', 'Sepuluh bunyi yang sering sulit bagi penutur Indonesia.')}</p>
${l ? `<p class="saran">${t('Practise this one next:', 'Latih ini berikutnya:')} <b>${l[0].n}</b> (${e(l[0].c[0])})</p>` : ''}
${BUNYI.map(b => { const u = persen(b.k, 'u'); return `<button class="baris" data-a="bunyi" data-v="${b.k}"><span><b>${namaBunyi(b)}</b><small>${b.p.slice(0, 2).map(x => x.join(' / ')).join(', ')}</small></span><span class="redup">${u == null ? '' : u + '%'}</span></button>`; }).join('')}
<p class="kecil redup">${t('The percentage shows how often your phone recognised the right word. Short words are hard for it, so treat a single miss lightly.', 'Persentase menunjukkan seberapa sering HP mengenali kata yang benar. Kata pendek memang sulit baginya, jadi satu kali meleset tidak perlu dirisaukan.')}</p>`; };
LAYAR.bunyi1 = k => { const b = BUNYI.find(x => x.k === k), u = persen(k, 'u'), d = persen(k, 'd');
  return `${kepala(b.n)}<div class="inti"><p style="margin-top:0">${e(dua(b.d))}</p></div>
<div class="dua" style="margin-top:12px">${b.p.slice(0, 4).map(x => x.map(w => `<button class="tbl" style="margin:0" data-a="ucap" data-v="${w}">${w}</button>`).join('')).join('')}</div>
<p class="kecil redup">${t('Tap each word and listen for the difference.', 'Ketuk tiap kata dan dengarkan bedanya.')}</p>
<button class="tbl" data-a="latihTelinga" data-v="${k}">${t('Train my ear', 'Latih telinga')}${d == null ? '' : ` (${d}%)`}</button>
<button class="tbl utama" data-a="latihBunyi" data-v="${k}">${t('Say the words', 'Ucapkan katanya')}${u == null ? '' : ` (${u}%)`}</button>
<h2>${t('In a sentence', 'Dalam kalimat')}</h2><p style="font-size:19px">${e(b.s)}</p><button class="tbl" data-a="latihUcap" data-v="${e(b.s)}">${t('Practise this sentence', 'Latih kalimat ini')}</button>`; };

let SB = null; // sesi yang sedang berjalan
const acak = l => { const a = l.slice(); for (let i = a.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [a[i], a[j]] = [a[j], a[i]]; } return a; };
function mulaiSesi(k, j) {
  const b = BUNYI.find(x => x.k === k);
  // Ucapan: utamakan kata sasaran, sesekali pasangannya. Telinga: selalu acak.
  const soal = acak(b.p).slice(0, 6).map((p, i) => { const s = j === 'u' ? (i % 3 === 2 ? 1 : 0) : Math.random() < 0.5 ? 0 : 1; return { w: p[s], lawan: p[1 - s], p }; });
  SB = { k, j, soal: acak(soal), i: 0, nilai: [], hasil: null }; buka('sesi', null, layarKini[0] === 'sesi');
  if (j === 'd') Mulut.ucap(SB.soal[0].w, 0.85);
}
LAYAR.sesi = () => {
  const b = BUNYI.find(x => x.k === SB.k), q = SB.soal[SB.i], h = SB.hasil;
  if (!q) { const n = Math.round(rerata(SB.nilai) * 100), sulit = SB.salah || [];
    return `${kepala(b.n)}<p class="skor">${n}%</p><p>${n >= 80 ? t('Strong round. Try another sound next.', 'Putaran yang bagus. Coba bunyi lain berikutnya.') : t('One more round will help. Listen to the pairs first.', 'Satu putaran lagi akan membantu. Dengarkan dulu pasangan katanya.')}</p>
${sulit.length ? `<h2>${t('Words to repeat', 'Kata untuk diulang')}</h2>${sulit.map(w => `<button class="baris" data-a="latihUcap" data-v="${w}">${w}</button>`).join('')}` : ''}
<button class="tbl utama" data-a="${SB.j === 'u' ? 'latihBunyi' : 'latihTelinga'}" data-v="${SB.k}">${t('Another round', 'Putaran lagi')}</button><button class="tbl" data-a="mundur">${t('Back to this sound', 'Kembali ke bunyi ini')}</button>`; }
  const kaki = `<button class="tbl utama" data-a="soalLanjut">${SB.i + 1 < SB.soal.length ? t('Next', 'Lanjut') : t('See result', 'Lihat hasil')}</button>`;
  const no = `<p class="redup">${SB.i + 1} / ${SB.soal.length}</p>`;
  if (SB.j === 'd') return `${kepala(t('Which word?', 'Kata yang mana?'))}${no}<button class="tbl" data-a="ucap" data-v="${q.w}">${t('Play again', 'Putar lagi')}</button>
<div class="dua">${q.p.map(w => `<button class="tbl ${h ? (w === q.w ? 'tepat' : w === h ? 'bahaya' : '') : ''}" style="min-height:84px;font-size:21px" data-a="tebak" data-v="${w}" ${h ? 'disabled' : ''}>${w}</button>`).join('')}</div>
${h ? `<p class="skor ${h === q.w ? 'baik' : 'buruk'}" role="status">${h === q.w ? t('Correct', 'Benar') : t(`It was "${q.w}"`, `Yang diputar "${q.w}"`)}</p>${kaki}` : ''}`;
  const teks = { tepat: [t('Clearly understood', 'Dipahami dengan jelas'), 'baik'], hampir: [t('Close. Say it once more', 'Hampir. Ucapkan sekali lagi'), ''], tertukar: [t(`It sounded like "${q.lawan}"`, `Terdengar seperti "${q.lawan}"`), 'buruk'], lain: [t('Not recognised', 'Tidak dikenali'), 'buruk'] };
  return `${kepala(t('Say the phrase', 'Ucapkan frasanya'))}${no}<div class="kartu-kata"><p class="redup" style="margin:0;font-size:19px">The word is</p><h1 style="font-size:40px">${q.w}</h1><p class="redup">${t('not', 'bukan')} ${q.lawan}</p><button class="tbl" data-a="ucap" data-v="${frasa(q.w)}">${t('Listen', 'Dengar')}</button></div>
<div role="status">${h ? `<p class="skor ${teks[h.n][1]}">${teks[h.n][0]}</p>${h.n === 'tepat' ? '' : `<p class="redup">${t('Your phone heard:', 'HP-mu mendengar:')} ${e(h.y)}</p><p>${e(dua(b.d))}</p>`}` : ''}</div>
<button class="tbl ${h ? '' : 'utama'}" id="rekamKata" data-a="rekamKata">${h ? t('Try again', 'Coba lagi') : t('Start speaking', 'Mulai bicara')}</button>${h ? kaki : `<button class="tbl" data-a="soalLanjut">${t('Skip', 'Lewati')}</button>`}`;
};
Object.assign(A, {
  bunyi: v => buka('bunyi1', v), latihBunyi: v => mulaiSesi(v, 'u'), latihTelinga: v => mulaiSesi(v, 'd'),
  tebak: v => { const q = SB.soal[SB.i], n = v === q.w ? 1 : 0; SB.hasil = v; SB.nilai.push(n); if (!n) (SB.salah = SB.salah || []).push(q.w); catatBunyi(SB.k, 'd', n); gambar(); },
  soalLanjut: () => { if (Telinga.aktif) Telinga.batal(); Mulut.diam(); SB.i++; SB.hasil = null; SB.dinilai = false; gambar(); if (SB.j === 'd' && SB.soal[SB.i]) Mulut.ucap(SB.soal[SB.i].w, 0.85); },
  rekamKata: (v, b) => {
    if (Telinga.aktif) { b.disabled = true; return Telinga.cukup(); }
    const q = SB.soal[SB.i]; tombolDengar(b);
    Telinga.mulai({ milik: 'sesi', sekali: true, petunjuk: [frasa(q.w), frasa(q.lawan)], siap: () => tombolSiap(b), selesai: (y, d) => {
      if (layarKini[0] !== 'sesi' || SB.soal[SB.i] !== q || d.batal) return;
      if (!y || d.gagal) { gambar(); if (!d.gagal) pesan(pesanSepi(d)); return; }
      const l = d.alternatif && d.alternatif.length ? d.alternatif : [y], n = nilaiKata(q.w, q.lawan, l);
      SB.hasil = { n, y };
      // Hanya percobaan pertama tiap kata yang dihitung, supaya mengulang tidak menaikkan skor.
      if (!SB.dinilai) { SB.dinilai = true; const s = n === 'tepat' ? 1 : n === 'hampir' ? 0.5 : 0; SB.nilai.push(s); if (s < 1) (SB.salah = SB.salah || []).push(q.w); catatBunyi(SB.k, 'u', s); }
      gambar();
    } });
  },
  titik: v => { mingguPilih = v; const k = $('#grafik'); if (k) k.outerHTML = grafik(); }
});

// ---------- Skor pelajaran ----------
const jepit = x => Math.max(0, Math.min(100, Math.round(x)));
/** Tata bahasa: 5 poin turun tiap 1 perbaikan per 100 kata. Kelancaran: 70% laju (40-130 kata/menit), 30% jeda panjang. */
function skor(u) {
  const o = { g: null, f: null };
  if (u.kata >= 30) o.g = jepit(100 - 5 * (u.kor / u.kata * 100));
  if (u.wpm) { const menit = u.dtk / 60; o.f = jepit(70 * Math.min(1, Math.max(0, (u.wpm - 40) / 90)) + 30 * (1 - Math.min(1, u.jeda / menit / 8))); }
  return o;
}
let SKOR = baca('skor', null);
function catatSkor(p) { const u = ukur(p), s = skor(u); SKOR.push({ id: p.id, tgl: p.tgl, g: s.g, f: s.f, kata: u.kata }); SKOR = SKOR.slice(-600); tulis('skor', SKOR); }
if (!SKOR) { SKOR = []; RIWAYAT.slice().reverse().forEach(catatSkor); } // pelajaran dari 0.1.0 ikut dihitung
function kartuSkor(u) {
  const s = skor(u), x = (n, a, k) => `<div><b>${n == null ? '-' : n}</b><span>${a}</span>${n == null ? `<small class="redup">${k}</small>` : ''}</div>`;
  return `<div class="angka" style="grid-template-columns:1fr 1fr">${x(s.g, t('grammar', 'tata bahasa'), t('needs 30 words', 'perlu 30 kata'))}${x(s.f, t('fluency', 'kelancaran'), t('needs longer spoken answers', 'perlu jawaban lisan lebih panjang'))}</div>
<p class="kecil redup">${t('Out of 100. Grammar counts fixes per 100 words; fluency uses speed and long pauses. These are practice estimates, not a CEFR or test score.', 'Dari 100. Tata bahasa menghitung perbaikan per 100 kata; kelancaran memakai laju dan jeda panjang. Ini perkiraan latihan, bukan nilai CEFR atau tes resmi.')}</p>`;
}
const tglDari = s => { const [a, b, c] = s.split('-').map(Number); return new Date(a, b - 1, c); };
const senin = d => { const x = new Date(d); x.setDate(x.getDate() - (x.getDay() + 6) % 7); return hariIni(x); };
function mingguan() {
  const m = []; for (let i = 7; i >= 0; i--) { const d = new Date(); d.setDate(d.getDate() - 7 * i); m.push({ w: senin(d), g: [], f: [], n: 0 }); }
  for (const s of SKOR) { const x = m.find(q => q.w === senin(tglDari(s.tgl))); if (!x) continue; x.n++; if (s.g != null) x.g.push(s.g); if (s.f != null) x.f.push(s.f); }
  return m.map(x => ({ w: x.w, n: x.n, g: x.g.length ? Math.round(rerata(x.g)) : null, f: x.f.length ? Math.round(rerata(x.f)) : null }));
}
let mingguPilih = null;
const tglPendek = w => tglDari(w).toLocaleDateString(S.bhs === 'id' ? 'id-ID' : 'en-GB', { day: 'numeric', month: 'short' });
function grafik() {
  const m = mingguan(); if (!m.some(x => x.g != null || x.f != null)) return `<p id="grafik" class="redup">${t('Finish a lesson with at least 30 words to see your first score.', 'Selesaikan pelajaran dengan minimal 30 kata untuk melihat skor pertamamu.')}</p>`;
  const L = 340, X = i => 34 + i * 41.5, Y = v => 12 + (100 - v) * 1.4, ada = m.map((x, i) => x.n ? i : -1).filter(i => i >= 0);
  const p = mingguPilih != null && m[mingguPilih] ? Number(mingguPilih) : ada[ada.length - 1], c = m[p];
  const garis = k => { let d = '', nyala = false; m.forEach((x, i) => { if (x[k] == null) { nyala = false; return; } d += (nyala ? 'L' : 'M') + X(i) + ' ' + Y(x[k]); nyala = true; });
    return `<path class="g-${k}" d="${d}"/>` + m.map((x, i) => x[k] == null ? '' : `<circle class="t-${k}" cx="${X(i)}" cy="${Y(x[k])}" r="${i === p ? 6 : 4.5}"/>`).join(''); };
  const v = x => x == null ? '-' : x, G1 = t('Grammar', 'Tata bahasa'), F1 = t('Fluency', 'Kelancaran');
  return `<div id="grafik" class="grafik"><p class="lgd"><span><i class="g"></i>${G1} <b>${v(c.g)}</b></span><span><i class="f"></i>${F1} <b>${v(c.f)}</b></span></p>
<p class="kecil redup" style="margin:2px 0 6px" role="status">${t(`Week of ${tglPendek(c.w)}, ${c.n} ${c.n === 1 ? 'lesson' : 'lessons'}`, `Minggu ${tglPendek(c.w)}, ${c.n} pelajaran`)}</p>
<svg viewBox="0 0 ${L} 182" role="img" aria-label="${t('Average weekly scores for the last eight weeks', 'Rata-rata skor mingguan delapan minggu terakhir')}">
${[0, 50, 100].map(y => `<line class="kisi" x1="34" x2="${L - 6}" y1="${Y(y)}" y2="${Y(y)}"/><text x="26" y="${Y(y) + 4}" text-anchor="end">${y}</text>`).join('')}
<line class="tegak" x1="${X(p)}" x2="${X(p)}" y1="12" y2="152"/>${garis('g')}${garis('f')}
${m.map((x, i) => i % 2 ? `<text x="${X(i)}" y="174" text-anchor="${i === 7 ? 'end' : 'middle'}" ${i === 7 ? 'dx="12"' : ''}>${tglPendek(x.w)}</text>` : '').join('')}
${m.map((x, i) => `<rect data-a="titik" data-v="${i}" x="${X(i) - 20.5}" y="0" width="41" height="182" fill="transparent"/>`).join('')}</svg>
<details><summary>${t('Show as a table', 'Lihat sebagai tabel')}</summary><table><tr><th>${t('Week', 'Minggu')}</th><th>${G1}</th><th>${F1}</th><th>${t('Lessons', 'Pelajaran')}</th></tr>${m.filter(x => x.n).map(x => `<tr><td>${tglPendek(x.w)}</td><td>${v(x.g)}</td><td>${v(x.f)}</td><td>${x.n}</td></tr>`).join('')}</table></details></div>`;
}

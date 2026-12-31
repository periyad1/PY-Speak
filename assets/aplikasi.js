'use strict';
// Tampilan dan alur. Semua teks dari AI atau pengguna lewat e() sebelum masuk HTML.
const $ = q => document.querySelector(q);
const e = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const baca = (k, d) => { try { return JSON.parse(HP.baca(k)) || d; } catch (x) { return d; } };
const tulis = (k, v) => { if (!HP.simpan(k, JSON.stringify(v))) pesan(t('Could not save. Check your free storage.', 'Gagal menyimpan. Periksa sisa memori HP.')); };
const S = Object.assign({ mulai: false, bhs: HP.bahasa() === 'in' || HP.bahasa() === 'id' ? 'id' : 'en', jelas: 'id', aksen: 'en-US', level: 'B1', minat: [], panjang: 12,
  laju: 0.95, suara: '', bebas: false, periksa: false, tema: 'auto', penyedia: 'openrouter', model: '', daftar: [], riset: '' }, baca('setelan', {}));
let KATA = baca('kata', []), INTI = baca('inti', []), RIWAYAT = baca('riwayat', []), STAT = baca('stat', { hari: {}, kata: 0, salah: {} });
let P = baca('jalan', null);
const t = (en, id) => S.bhs === 'id' ? id : en;
const dua = a => a[S.bhs === 'id' ? 1 : 0];
const setel = o => { Object.assign(S, o); tulis('setelan', S); };
const hariIni = (d = new Date()) => d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');

const G = {
  kembali: '<path d="M15 5l-7 7 7 7"/>', tutup: '<path d="M6 6l12 12M18 6L6 18"/>', mik: '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0014 0M12 18v3"/>',
  cek: '<path d="M5 12.5l4.5 4.5L19 7"/>', putar: '<path d="M4 9v6h4l5 4V5L8 9zM16.5 9a4 4 0 010 6M19 6.5a8 8 0 010 11"/>', lagi: '<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3.5"/>', simpan: '<path d="M7 4h10v16l-5-4-5 4z"/>'
};
const ikon = n => `<svg viewBox="0 0 24 24" aria-hidden="true">${G[n]}</svg>`;
const kuti = (k, w) => `<svg class="kuti ${k || ''}" viewBox="0 0 102 70" width="${w || 34}" aria-hidden="true"><path d="M8 34C8 15 20 4 36 2c3 0 4 4 1 5-7 3-10 7-10 11 11 0 18 7 18 17S37 52 27 52 8 45 8 34Z"/><path d="M56 34C56 15 68 4 84 2c3 0 4 4 1 5-7 3-10 7-10 11 11 0 18 7 18 17S85 52 75 52 56 45 56 34Z"/><g class="mata"><circle cx="28" cy="35" r="5.5"/><circle cx="74" cy="35" r="5.5"/></g><path class="mulut" d="M42 59q9 7 18 0"/></svg>`;
const kepala = (j, a) => `<div class="atas"><button class="ikon" data-a="${a || 'mundur'}" aria-label="${t('Back', 'Kembali')}">${ikon('kembali')}</button><h1>${e(j)}</h1></div>`;

let waktuPesan;
function pesan(x) { const p = $('#pesan'); p.textContent = x; p.hidden = false; clearTimeout(waktuPesan); waktuPesan = setTimeout(() => { p.hidden = true; }, 4200); }
function lembar(h) { $('#lembar').innerHTML = h; $('#lembar').hidden = $('#tirai').hidden = false; $('#lembar').scrollTop = 0; }
function tutupLembar() { if (Telinga.aktif && Telinga.milik === 'lembar') Telinga.batal(); $('#lembar').hidden = $('#tirai').hidden = true; }
function galatTeks(x) {
  const r = x && x.rinci ? ' (' + x.rinci + ')' : '';
  switch (x && x.kode) {
    case 'jaringan': return t('No connection to the AI. Check your internet, then try again.', 'Tidak tersambung ke AI. Periksa internet, lalu coba lagi.');
    case 'tanpaKunci': return t('Add your free API key first, in Settings.', 'Isi dulu kunci API gratismu di Setelan.');
    case 'kebijakan': return t('Your OpenRouter privacy settings block the free models. Allow free endpoints at openrouter.ai/settings/privacy, or use Groq.', 'Setelan privasi OpenRouter-mu memblokir model gratis. Izinkan di openrouter.ai/settings/privacy, atau pakai Groq.');
    case 'kunciTerkunci': return t('Your key is saved, but the phone could not unlock it just now. Try again, or restart the phone.', 'Kuncimu tersimpan, tetapi HP gagal membukanya saat ini. Coba lagi, atau mulai ulang HP.');
    case 'kunci': return t('The AI provider refused this key. Check it in Settings.', 'Penyedia AI menolak kunci ini. Periksa di Setelan.') + r;
    case 'tanpaGratis': return t('This Google project has no free tier, so the key only works with paid billing. Use Groq, or a key from another project.', 'Proyek Google ini tidak punya paket gratis, jadi kuncinya hanya jalan bila berbayar. Pakai Groq, atau kunci dari proyek lain.');
    case 'verifikasi': return t('Google asks you to verify this project first. Do it in AI Studio, then test again.', 'Google meminta proyek ini diverifikasi dulu. Lakukan di AI Studio, lalu uji lagi.');
    case 'kuota': return t('The free limit is used up for now. Wait a minute; if it still fails, the daily limit is reached.', 'Batas gratis sedang habis. Tunggu semenit; bila tetap gagal, berarti batas harian tercapai.');
    case 'model': return t('This AI model is no longer available. Refresh the model list in Settings.', 'Model AI ini sudah tidak ada. Perbarui daftar model di Setelan.');
    case 'sibuk': return t('The AI service is busy. Try again in a moment.', 'Layanan AI sedang sibuk. Coba lagi sebentar.');
    case 'format': return t('The AI gave an unreadable answer. Try again.', 'Jawaban AI tidak terbaca. Coba lagi.');
    default: return t('Something went wrong. Try again.', 'Ada kendala. Coba lagi.') + r;
  }
}

// ---------- Suara ----------
const Mulut = {
  id: 0, selesai: null,
  ucap(x, laju, selesai) {
    if (Telinga.aktif) Telinga.batal();
    const n = 'u' + (++this.id); this.kini = n; this.selesai = selesai || null;
    HP.ucap(x, S.aksen, S.suara, laju || S.laju, n);
  },
  diam() { this.kini = null; this.selesai = null; HP.hening(); wajah(''); },
  akhir(d) {
    if (d.id !== this.kini) return;
    wajah(''); const f = this.selesai; this.kini = null; this.selesai = null;
    if (d.tanpaBahasa) pesan(t('English voice data is not installed. Open Settings > Phone voice settings.', 'Suara bahasa Inggris belum terpasang. Buka Setelan > Setelan suara HP.'));
    if (f && !d.gagal) f();
  }
};
// Pengenal suara Android berhenti sendiri saat orang berpikir sejenak, jadi disambung ulang sampai pengguna selesai.
const Telinga = {
  aktif: false, milik: '', bagian: [], sementara: '', jeda: 0, bicara: 0, hampa: 0, kali: 0,
  mulai(o) {
    Mulut.diam();
    Object.assign(this, { aktif: true, tutup: false, milik: o.milik || '', opsi: o, bagian: [], alternatif: [], sementara: '', jeda: 0, bicara: 0, hampa: 0, ulangGalat: 0, adaSuara: false, kode: 0, akhirKata: 0, awal: 0 });
    this.sambung(); wajah('dengar'); o.ubah && o.ubah('');
  },
  sambung() { HP.dengar(S.aksen, (this.opsi.petunjuk || []).join('|')); },
  siap() { if (this.aktif && !this.tutup && this.opsi.siap) this.opsi.siap(); },
  teks() { return this.bagian.concat(this.sementara || []).join(' ').replace(/\s+/g, ' ').trim(); },
  catat() {
    const n = Date.now();
    if (this.akhirKata) { const d = n - this.akhirKata; if (d > 1600) this.jeda++; this.bicara += Math.min(d, 1600); }
    this.akhirKata = n;
  },
  sebagian(l) {
    if (!this.aktif || !l[0]) return;
    clearTimeout(this.kirimNanti);
    if (l[0] !== this.sementara) this.catat();
    this.sementara = l[0]; this.hampa = 0; this.opsi.ubah && this.opsi.ubah(this.teks());
  },
  hasil(l) {
    if (!this.aktif) return;
    if (l[0]) { this.bagian.push(l[0]); this.alternatif = l; this.hampa = 0; } else if (this.sementara) this.bagian.push(this.sementara);
    this.sementara = ''; this.opsi.ubah && this.opsi.ubah(this.teks());
    if (this.tutup || this.opsi.sekali) return this.beres();
    this.sambung();
    if (this.opsi.otomatis && this.teks()) { clearTimeout(this.kirimNanti); this.kirimNanti = setTimeout(() => this.beres(), 1900); }
  },
  galat(k) {
    if (!this.aktif) return;
    if (this.sementara) { this.bagian.push(this.sementara); this.sementara = ''; }
    this.kode = k;
    if (this.tutup) return this.beres();
    if (k === 6 || k === 7) { // 6 = hening, 7 = ada suara tetapi tidak dikenali
      if (this.opsi.sekali && this.adaSuara) return this.beres(true);
      if (this.opsi.otomatis && this.teks()) return; // kirimNanti yang menyelesaikan
      if (++this.hampa < (this.opsi.otomatis ? 1 : this.opsi.sekali ? 3 : 4)) return this.sambung();
      return this.beres(true);
    }
    if ((k === 8 || k === 5 || k === 11) && ++this.ulangGalat < 4) { setTimeout(() => this.aktif && !this.tutup && this.sambung(), 350); return; }
    const o = this.opsi, x = this.teks(); this.berhenti();
    if (k === 9) lembar(`<h2 style="margin-top:0">${t('Microphone is off', 'Mikrofon belum diizinkan')}</h2><p>${t('PY-Speak needs the microphone only while you are speaking.', 'PY-Speak memakai mikrofon hanya saat kamu berbicara.')}</p><button class="tbl utama" data-a="izinMik">${t('Open app permissions', 'Buka izin aplikasi')}</button><button class="tbl" data-a="tutup">${t('Not now', 'Nanti saja')}</button>`);
    else pesan(k === 1 || k === 2 ? t('Speech recognition needs internet, or an English offline pack.', 'Pengenal suara butuh internet, atau paket offline bahasa Inggris.')
      : k === 12 || k === 13 ? t('This phone has no English speech pack yet. Add it in the Google app voice settings.', 'HP ini belum punya paket suara Inggris. Tambahkan di setelan suara aplikasi Google.')
      : k === 100 ? t('No speech recognition on this phone. Install or enable the Google app, or type instead.', 'Tidak ada pengenal suara di HP ini. Pasang atau aktifkan aplikasi Google, atau ketik saja.')
      : t('The microphone stopped. Tap to try again.', 'Mikrofon berhenti. Ketuk untuk mencoba lagi.') + ' (' + k + ')');
    o.selesai && o.selesai(x, { gagal: true });
  },
  cukup() { if (!this.aktif || this.tutup) return; this.tutup = true; clearTimeout(this.kirimNanti); HP.cukup(); this.jaga = setTimeout(() => this.beres(), 4000); },
  berhenti() { this.aktif = false; clearTimeout(this.jaga); clearTimeout(this.kirimNanti); HP.batalDengar(); wajah(''); const m = $('.mik'); if (m) m.style.setProperty('--v', 0); },
  batal() { const o = this.opsi, a = this.aktif; this.berhenti(); if (a && o.selesai) o.selesai('', { batal: true }); },
  beres(sepi) { if (!this.aktif) return; const o = this.opsi, x = this.teks(), d = { dtk: this.bicara / 1000, jeda: this.jeda, alternatif: this.alternatif, sepi: !!sepi, adaSuara: this.adaSuara, kode: this.kode }; this.berhenti(); o.selesai && o.selesai(x, d); }
};
function wajah(k) { const w = document.querySelectorAll('.guru .kuti'); if (w.length) w[w.length - 1].setAttribute('class', 'kuti ' + k); const b = $('#kuti-besar .kuti'); if (b) b.setAttribute('class', 'kuti ' + k); }
window.PYE = (n, d) => {
  if (n === 'jawab') AI.jawab(d);
  else if (n === 'sebagian') Telinga.sebagian(d.teks);
  else if (n === 'hasil') Telinga.hasil(d.teks);
  else if (n === 'galat') Telinga.galat(d.kode);
  else if (n === 'siap') Telinga.siap();
  else if (n === 'mulai') Telinga.adaSuara = true;
  else if (n === 'rms') { const m = $('.mik.nyala'); if (m) m.style.setProperty('--v', Math.max(0, Math.min(1, (d.db + 1) / 10)).toFixed(2)); }
  else if (n === 'ucapMulai') { if (d.id === Mulut.kini) wajah('bicara'); }
  else if (n === 'ucapSelesai') Mulut.akhir(d);
  else if (n === 'tema') tema();
  else if (n === 'jeda') { if (Telinga.aktif) { const o = Telinga.opsi, x = Telinga.teks(); Telinga.berhenti(); o.selesai && o.selesai(x, { gagal: true }); } Mulut.kini = null; Mulut.selesai = null; wajah(''); }
};
function tema() { const g = S.tema === 'gelap' || (S.tema === 'auto' && HP.gelap()); document.documentElement.dataset.tema = g ? 'gelap' : 'terang'; HP.bilah(g); }

// ---------- Navigasi ----------
let jejak = [], layarKini = null;
const LAYAR = {};
function buka(n, arg, ganti) {
  if (Telinga.aktif) Telinga.batal(); Mulut.diam(); tutupLembar();
  if (layarKini && !ganti) jejak.push(layarKini);
  if (['beranda', 'latih', 'kemajuan', 'setelan'].includes(n)) jejak = n === 'beranda' ? [] : [['beranda']];
  layarKini = [n, arg]; gambar();
}
function gambar() {
  const [n, arg] = layarKini, m = $('#layar');
  m.className = n === 'obrol' ? 'obrol' : ''; document.documentElement.lang = S.bhs;
  m.innerHTML = LAYAR[n](arg); m.scrollTop = 0;
  const utama = ['beranda', 'latih', 'kemajuan', 'setelan'], b = $('#bawah'); b.hidden = !utama.includes(n);
  b.innerHTML = [['beranda', 'Speak', 'Bicara'], ['latih', 'Practice', 'Latihan'], ['kemajuan', 'Progress', 'Kemajuan'], ['setelan', 'Settings', 'Setelan']]
    .map(x => `<button data-a="tab" data-v="${x[0]}" ${x[0] === n ? 'aria-current="page"' : ''}>${t(x[1], x[2])}</button>`).join('');
  if (n === 'obrol') isiObrol();
  if (window.sesudahGambar) sesudahGambar();
}
function mundur() { const x = jejak.pop() || [S.mulai ? 'beranda' : 'sambut']; layarKini = null; if (Telinga.aktif) Telinga.batal(); Mulut.diam(); tutupLembar(); layarKini = x; gambar(); }
window.PYBack = () => {
  if (!$('#lembar').hidden) { tutupLembar(); return true; }
  if (!layarKini || layarKini[0] === 'beranda' || (layarKini[0] === 'sambut' && !S.mulai)) return false;
  mundur(); return true;
};
const pilih = (k, l, v) => `<div class="pilih" role="group">${l.map(x => `<button data-a="atur" data-k="${k}" data-v="${e(x[0])}" aria-pressed="${String(x[0]) === String(v)}">${e(x[1])}</button>`).join('')}</div>`;
const pilihLevel = () => pilih('level', ISI.level.map(l => [l[0], l[0] + ' ' + t(l[1], l[2])]), S.level);

// ---------- Sambutan ----------
let gantiKunci = false, tungguMasuk = ''; // '' | 'balik' | 'kode'
const isiMasuk = () => tungguMasuk === 'kode' ? `<p style="margin-top:18px">${t('Approve PY-Speak in the browser, copy the code it shows, then paste it here.', 'Setujui PY-Speak di browser, salin kode yang muncul, lalu tempel di sini.')}</p>
<label class="isian">${t('Code', 'Kode')}<input id="kodeMasuk" type="text" autocomplete="off" autocapitalize="off" spellcheck="false"></label><button class="tbl utama" data-a="kirimKode">${t('Connect', 'Sambungkan')}</button><button class="tbl" data-a="masukBatal">${t('Start over', 'Ulangi dari awal')}</button>`
  : tungguMasuk ? `<div class="inti"><h3>${t('Waiting for you in the browser', 'Menunggu persetujuanmu di browser')}</h3><p style="margin-bottom:0">${t('Sign in, approve PY-Speak, then come back here.', 'Masuk, setujui PY-Speak, lalu kembali ke sini.')}</p></div>
<button class="tbl" data-a="masukKode">${t('It did not come back? Use a code', 'Tidak kembali sendiri? Pakai kode')}</button><button class="tbl" data-a="masukBatal">${t('Cancel', 'Batal')}</button>`
  : `<p style="margin-top:18px">${t('No key to copy. Sign in to OpenRouter, or create a free account there, and approve PY-Speak. The key is made and installed for you.', 'Tidak perlu menyalin kunci. Masuk ke OpenRouter, atau buat akun gratis di sana, lalu setujui PY-Speak. Kuncinya dibuat dan dipasang otomatis.')}</p>
<button class="tbl utama" data-a="masuk">${t('Sign in and connect', 'Masuk dan sambungkan')}</button>`;
LAYAR.kunci = () => {
  const g = S.penyedia === 'gemini', rt = S.penyedia === 'openrouter', ada = HP.keadaanKunci(S.penyedia);
  return `${kepala(t('Connect the free AI', 'Sambungkan AI gratis'))}
<p>${t('PY-Speak uses your own free key, so there is nothing to pay the app.', 'PY-Speak memakai kunci gratismu sendiri, jadi tidak ada biaya ke aplikasi.')}</p>
<label class="isian">${t('Provider', 'Penyedia')}</label>${pilih('penyedia', [['openrouter', t('Automatic', 'Otomatis')], ['groq', 'Groq'], ['gemini', 'Gemini']], S.penyedia)}
${ada && !gantiKunci ? `<div class="inti" id="kunciAda"><h3>${ada === 1 ? t('Your key is saved', 'Kuncimu sudah tersimpan') : t('Saved, but locked', 'Tersimpan, tetapi terkunci')}</h3><p style="margin-bottom:0">${ada === 1 ? t(`Ends in ${e(HP.akhirKunci(S.penyedia))}. You do not need to enter it again.`, `Berakhiran ${e(HP.akhirKunci(S.penyedia))}. Tidak perlu dimasukkan lagi.`) : e(galatTeks({ kode: 'kunciTerkunci' }))}</p></div>
<button class="tbl utama" data-a="cekKunci">${t('Test the connection', 'Uji sambungan')}</button><button class="tbl" data-a="gantiKunci">${rt ? t('Sign in again', 'Masuk ulang') : t('Use a different key', 'Pakai kunci lain')}</button>`
  : rt ? isiMasuk() : `<p style="margin-top:18px"><b>1.</b> ${t('Open the key page, sign in and create a key. Then copy it.', 'Buka halaman kunci, masuk, buat kunci, lalu salin.')}</p>
<button class="tbl" data-a="bukaKunci">${g ? t('Open Google AI Studio', 'Buka Google AI Studio') : t('Open Groq Console', 'Buka Groq Console')}</button>
<p style="margin-top:18px"><b>2.</b> ${t('Come back here. You only do this once.', 'Kembali ke sini. Cukup sekali saja.')}</p>
<button class="tbl utama" data-a="tempelKunci">${t('Paste and connect', 'Tempel dan sambungkan')}</button>
<label class="isian"><span>${t('Or enter it yourself', 'Atau isi sendiri')}</span><input id="kunci" type="password" autocomplete="off" autocapitalize="off" spellcheck="false"></label>
<button class="tbl" data-a="cekKunci">${t('Save and test', 'Simpan dan uji')}</button>`}
<p class="kecil redup" style="margin-top:18px">${rt ? t('OpenRouter allows 50 free requests a day, about three 12-answer lessons. Some free models may use your text for training, so do not share secrets or unpublished research.', 'OpenRouter memberi 50 permintaan gratis sehari, sekitar tiga pelajaran 12 jawaban. Sebagian model gratis dapat memakai teksmu untuk pelatihan, jadi jangan kirim rahasia atau riset yang belum terbit.') : g ? t('On the free tier, Google may use what you send to improve its products. Do not share secrets or unpublished research.', 'Pada paket gratis, Google dapat memakai yang kamu kirim untuk mengembangkan produknya. Jangan kirim rahasia atau riset yang belum terbit.') : t('Your conversation is sent to Groq. Read its data policy before sharing anything private.', 'Percakapanmu dikirim ke Groq. Baca kebijakan datanya sebelum membagikan hal pribadi.')} ${t('The key is stored encrypted on this phone.', 'Kunci disimpan terenkripsi di HP ini.')}</p>
${S.mulai ? '' : `<button class="tbl" data-a="nanti">${t('Do this later', 'Nanti saja')}</button>`}`;
};

// ---------- Beranda ----------
function rentetan() { let n = 0; const d = new Date(); if (!STAT.hari[hariIni(d)]) d.setDate(d.getDate() - 1); while (STAT.hari[hariIni(d)]) { n++; d.setDate(d.getDate() - 1); } return n; }
LAYAR.topik = () => `${kepala(t('Conversation', 'Percakapan'))}
<label class="isian">${t('Your own topic', 'Topikmu sendiri')}<input id="topik" type="text" maxlength="160"></label><button class="tbl utama" data-a="mulaiTopik">${t('Start', 'Mulai')}</button>
<h2>${t('Or pick one', 'Atau pilih satu')}</h2>${ISI.topik.map((x, i) => `<button class="baris" data-a="topik" data-v="${i}">${e(dua(x))}</button>`).join('')}`;
LAYAR.peran = () => `${kepala(t('Role-play', 'Bermain peran'))}${ISI.peran.map((x, i) => `<button class="baris" data-a="peran" data-v="${i}">${e(dua(x.j))}</button>`).join('')}
<h2>${t('Your own scene', 'Adeganmu sendiri')}</h2>
<label class="isian">${t('Situation', 'Situasi')}<textarea id="situasi" maxlength="600"></textarea></label>
<label class="isian">${t('You are', 'Kamu sebagai')}<input id="aku" type="text" maxlength="80"></label><label class="isian">${t('Kuti is', 'Kuti sebagai')}<input id="guru" type="text" maxlength="80"></label>
<button class="tbl utama" data-a="peranSendiri">${t('Start scene', 'Mulai adegan')}</button>`;
LAYAR.akademik = () => `${kepala(t('Academic', 'Akademik'))}
<label class="isian">${t('About your research (optional)', 'Tentang risetmu (opsional)')}<small>${t('A title and a few sentences make the questions sharper. This text is sent to the AI provider, so leave out unpublished or restricted details.', 'Judul dan beberapa kalimat membuat pertanyaan lebih tajam. Teks ini dikirim ke penyedia AI, jadi jangan masukkan rincian yang belum terbit atau terbatas.')}</small><textarea id="riset" maxlength="3000">${e(S.riset)}</textarea></label>
<h2>${t('Choose a session', 'Pilih sesi')}</h2>${ISI.akademik.map((x, i) => `<button class="baris" data-a="akademik" data-v="${i}"><span>${e(dua(x.j))}<small>${e(dua(x.d))}</small></span></button>`).join('')}`;
LAYAR.bacaan = () => `${kepala(t('Read and talk', 'Baca lalu bahas'))}${ISI.bacaan.map((x, i) => `<button class="baris" data-a="bacaan" data-v="${i}">${e(x.j)}</button>`).join('')}
<h2>${t('A new text about', 'Teks baru tentang')}</h2><input id="bahas" type="text" maxlength="120" aria-label="${t('Topic', 'Topik')}"><button class="tbl utama" data-a="buatBacaan">${t('Write one for me', 'Buatkan')}</button>
<p class="kecil redup">${t('Written by AI for language practice. Do not rely on it for facts.', 'Ditulis AI untuk latihan bahasa. Jangan dijadikan sumber fakta.')}</p>
<h2>${t('Paste your own', 'Tempel teks sendiri')}</h2><textarea id="tempel" maxlength="6000" aria-label="${t('Your text', 'Teksmu')}"></textarea><button class="tbl" data-a="tempelBacaan">${t('Use this text', 'Pakai teks ini')}</button>`;
const kataKlik = x => String(x).split(/([A-Za-z]+(?:['’-][A-Za-z]+)*)/).map((w, i) => i % 2 ? `<span data-a="kata">${e(w)}</span>` : e(w)).join('');
// Garis bawahi bagian yang salah; rentang dihitung di teks asli supaya tidak merusak HTML.
function garisi(x, kor, i) {
  const r = [];
  for (const c of kor) {
    const w = c.salah.match(/[\p{L}\p{N}]+/gu); if (!w) continue;
    const re = new RegExp('(?<![\\p{L}\\p{N}])' + w.join('[^\\p{L}\\p{N}]+') + '(?![\\p{L}\\p{N}])', 'giu');
    for (let m; (m = re.exec(x));) { const a = m.index, b = a + m[0].length; if (!r.some(q => a < q[1] && b > q[0])) { r.push([a, b]); break; } }
  }
  r.sort((a, b) => a[0] - b[0]); let h = '', n = 0;
  for (const [a, b] of r) { h += e(x.slice(n, a)) + `<u data-a="lihatKor" data-i="${i}">${e(x.slice(a, b))}</u>`; n = b; }
  return h + e(x.slice(n));
}
LAYAR.teks = b => `${kepala(b.j)}<div class="bacaan">${b.t.split(/\n+/).map(x => `<p>${kataKlik(x)}</p>`).join('')}</div><p class="kecil redup">${t('Tap a word for its meaning.', 'Ketuk kata untuk melihat artinya.')}</p>
<button class="tbl" data-a="bacakan">${t('Read it to me', 'Bacakan')}</button><button class="tbl utama" data-a="bahasBacaan">${t('Talk about it', 'Bahas sekarang')}</button>`;

// ---------- Pelajaran ----------
let sibuk = false, urut = 0, mengetik = false, draf = '';
// Kunci ada tetapi setelan model hilang: sambungkan sendiri, jangan meminta kunci lagi.
async function sambungUlang() {
  const py = S.penyedia;
  try { const l = await AI.model(py), m = await AI.uji(py, l); if (S.penyedia !== py) return false; setel({ daftar: l, model: m, mulai: true }); return true; }
  catch (x) { pesan(galatTeks(x)); return false; }
}
function mulaiPelajaran(o) {
  if (!S.model && HP.keadaanKunci(S.penyedia)) { pesan(t('Connecting...', 'Menyambungkan...')); return sambungUlang().then(ok => ok ? mulaiPelajaran(o) : buka('kunci')); }
  if (!S.model) { pesan(t('Connect the free AI first.', 'Sambungkan AI gratis dulu.')); return buka('kunci'); }
  P = Object.assign({ id: Date.now(), pesan: [], n: 0, batas: o.jenis === 'bebas' ? 0 : S.panjang, tgl: hariIni() }, o);
  tulis('jalan', P); mengetik = false; draf = ''; jejak = [['beranda']]; layarKini = ['obrol']; gambar(); balas();
}
LAYAR.obrol = () => `<div class="kepala"><button class="ikon" data-a="mundur" aria-label="${t('Back', 'Kembali')}">${ikon('kembali')}</button><div><h3>${e(P.judul)}</h3></div><button class="ikon" data-a="menuObrol" aria-label="${t('Lesson options', 'Pilihan pelajaran')}">${ikon('lagi')}</button></div>
<div class="maju"><i style="width:0"></i></div><div id="alur"></div><div id="kendali"></div>`;
function gelembung(m, i) {
  if (m.r === 'guru') return `<div class="guru">${kuti()}<div><div class="kata ${S.tutupTeks && !m.buka ? 'tutup' : ''}" data-i="${i}">${kataKlik(m.t)}</div>${m.lihat && m.arti ? `<div class="arti">${e(m.arti)}</div>` : ''}
<div class="alat"><button data-a="ulang" data-i="${i}" aria-label="${t('Listen again', 'Dengar lagi')}">${ikon('putar')}</button><button data-a="pelan" data-i="${i}">${t('Slower', 'Pelan')}</button><button data-a="arti" data-i="${i}">${S.tutupTeks && !m.buka ? t('Show text', 'Lihat teks') : m.lihat ? t('Hide', 'Tutup arti') : t('Translate', 'Terjemah')}</button></div></div></div>`;
  const k = m.koreksi || [], h = garisi(m.t, k, i);
  return `<div class="saya">${h}${m.dinilai ? (k.length || m.alami || m.tip ? `<button class="cek ${k.length ? '' : 'bersih'}" data-a="lihatKor" data-i="${i}">${k.length ? t(k.length === 1 ? 'See 1 fix' : `See ${k.length} fixes`, `Lihat ${k.length} perbaikan`) : m.tip ? t('No mistakes. See the tip', 'Tanpa kesalahan. Lihat saran') : t('Correct. See a more natural way', 'Benar. Lihat versi lebih alami')}</button>` : `<span class="cek bersih">${t('No mistakes', 'Tanpa kesalahan')}</span>`) : ''}</div>`;
}
function isiObrol(galat) {
  const a = $('#alur'); if (!a) return;
  a.innerHTML = P.pesan.map(gelembung).join('') + (sibuk ? `<div class="guru">${kuti('pikir')}<div class="tunggu">${t('Thinking', 'Berpikir')}...</div></div>` : '')
    + (galat ? `<div class="galat"><p style="margin-top:0">${e(galatTeks(galat))}</p><button class="tbl" data-a="cobaLagi">${t('Try again', 'Coba lagi')}</button>${['kunci', 'tanpaKunci', 'model', 'kuota', 'tanpaGratis', 'verifikasi', 'kunciTerkunci'].includes(galat.kode) ? `<button class="tbl" data-a="ke" data-v="kunci">${t('AI settings', 'Setelan AI')}</button>` : ''}</div>` : '')
    + (!sibuk && !galat && P.batas && P.n >= P.batas ? `<button class="tbl utama" data-a="akhiri">${t('Finish and see my takeaway', 'Selesai dan lihat intinya')}</button><button class="tbl" data-a="tambah">${t('Keep talking', 'Lanjut mengobrol')}</button>` : '');
  a.scrollTop = a.scrollHeight;
  $('.maju i').style.width = P.batas ? Math.min(100, P.n / P.batas * 100) + '%' : '0';
  kendali();
}
function kendali() {
  const k = $('#kendali'); if (!k) return;
  const mati = sibuk || !P.pesan.length || P.pesan[P.pesan.length - 1].r === 'saya';
  if (mengetik) { k.innerHTML = `<div class="ketik"><textarea id="ketikan" maxlength="1500" aria-label="${t('Your answer', 'Jawabanmu')}">${e(draf)}</textarea><button class="tbl utama" data-a="kirimKetik" ${mati ? 'disabled' : ''}>${t('Send', 'Kirim')}</button></div><button class="tbl" style="min-height:46px" data-a="pakaiMik">${t('Speak instead', 'Pakai suara')}</button>`; return; }
  k.innerHTML = `<div id="langsung">${mati ? '' : S.bebas ? t('Hands-free is on. Tap to start.', 'Mode bebas tangan aktif. Ketuk untuk mulai.') : t('Tap, speak, tap again when done', 'Ketuk, bicara, ketuk lagi bila selesai')}</div>
<div class="tombol"><button data-a="bantu">${t('Help me answer', 'Bantu jawab')}</button><button class="mik" data-a="mik" ${mati ? 'disabled' : ''} aria-label="${t('Speak', 'Bicara')}">${ikon('mik')}</button><button data-a="ketik">${t('Type', 'Ketik')}</button></div>`;
}
function dengarkan() {
  if (sibuk || !$('.mik')) return;
  const m = $('.mik'); m.classList.add('nyala'); m.innerHTML = ikon('cek'); m.setAttribute('aria-label', t('Done', 'Selesai'));
  const l = $('#langsung');
  Telinga.mulai({ milik: 'obrol', otomatis: S.bebas,
    ubah: x => { l.textContent = x || t('Listening...', 'Mendengarkan...'); l.classList.toggle('isi', !!x); l.scrollTop = l.scrollHeight; },
    selesai: (x, d) => {
      if (!$('#kendali')) return;
      if (d.batal || !x) { kendali(); if (d.sepi) pesan(t('I did not hear anything. Tap the microphone to try again.', 'Tidak terdengar apa-apa. Ketuk mikrofon untuk mencoba lagi.')); return; }
      if (S.periksa || d.gagal) { draf = x; mengetik = true; P.ukur = { dtk: d.dtk, jeda: d.jeda }; return kendali(); }
      kirimSaya(x, d);
    } });
}
const jumlahKata = x => (x.match(/[\p{L}\p{N}']+/gu) || []).length;
function kirimSaya(x, d) {
  P.pesan.push({ r: 'saya', t: x, dtk: d && d.dtk || 0, jeda: d && d.jeda || 0 }); P.n++; draf = ''; mengetik = false; P.ukur = null;
  tulis('jalan', P); balas();
}
async function balas() {
  const p = P, u = ++urut; sibuk = true; isiObrol();
  try {
    const ulang = Object.entries(STAT.salah).filter(x => x[1] > 1).sort((a, b) => b[1] - a[1]).slice(0, 4).map(x => x[0]);
    const o = await AI.giliran(S, p, ulang);
    if (u !== urut || P !== p) return;
    const s = p.pesan[p.pesan.length - 1];
    if (s && s.r === 'saya') {
      Object.assign(s, { koreksi: o.koreksi, alami: o.alami, tip: o.tip, dinilai: true });
      STAT.kata += jumlahKata(s.t); o.koreksi.forEach(k => { if (k.jenis) { const j = k.jenis.toLowerCase(); STAT.salah[j] = (STAT.salah[j] || 0) + 1; } }); tulis('stat', STAT);
    }
    p.pesan.push({ r: 'guru', t: o.t, arti: o.arti, saran: o.saran }); tulis('jalan', p); sibuk = false;
    if (layarKini[0] !== 'obrol') return;
    isiObrol();
    const habis = p.batas && p.n >= p.batas;
    Mulut.ucap(o.t, 0, () => { if (S.bebas && !habis && layarKini[0] === 'obrol' && $('#lembar').hidden && !mengetik) dengarkan(); });
  } catch (x) { if (u !== urut) return; sibuk = false; if (!(x instanceof AI.Galat)) { console.error(x); x = new AI.Galat('lain', x.message); } if (layarKini[0] === 'obrol') isiObrol(x); }
}
function lembarKoreksi(m) {
  lembar(`<h2 style="margin-top:0">${m.koreksi.length ? t('What to fix', 'Yang perlu diperbaiki') : t('Your answer', 'Jawabanmu')}</h2>
${m.koreksi.map(k => `<div class="kor"><s>${e(k.salah)}</s><br><b>${e(k.benar)}</b><p>${e(k.alasan)}</p></div>`).join('')}
${m.alami ? `<div class="alami"><b>${t('More natural', 'Lebih alami')}</b><p>${e(m.alami)}</p><div class="alat"><button data-a="ucap" data-v="${e(m.alami)}">${ikon('putar')} ${t('Listen', 'Dengar')}</button><button data-a="latihUcap" data-v="${e(m.alami)}">${ikon('mik')} ${t('Say it', 'Ucapkan')}</button></div></div>` : ''}
${m.tip ? `<p class="saran">${e(m.tip)}</p>` : ''}<p class="kecil redup">${t('If a word is not what you said, the phone misheard you.', 'Bila ada kata yang bukan ucapanmu, HP salah dengar.')}</p><button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`);
}
async function akhiri() {
  const p = P, saya = p.pesan.filter(m => m.r === 'saya');
  if (!saya.length) { P = null; tulis('jalan', null); return buka('beranda'); }
  sibuk = true; urut++; Mulut.diam(); isiObrol();
  try {
    p.inti = await AI.inti(S, p); p.selesai = true; sibuk = false;
    selesaikan(p); if (P === p) { P = null; tulis('jalan', null); }
    if (layarKini[0] === 'obrol') buka('rangkum', p.id, true); else pesan(t('Your takeaway is ready in Progress.', 'Intinya sudah siap di Kemajuan.'));
  } catch (x) { sibuk = false; if (layarKini[0] !== 'obrol') return; isiObrol();
    lembar(`<h2 style="margin-top:0">${t('The takeaway is not ready', 'Intinya belum siap')}</h2><p>${e(galatTeks(x))}</p><button class="tbl utama" data-a="akhiri">${t('Try again', 'Coba lagi')}</button><button class="tbl" data-a="akhiriTanpa">${t('Finish without it', 'Selesai tanpa itu')}</button>`); }
}
function selesaikan(p) { const h = hariIni(); STAT.hari[h] = (STAT.hari[h] || 0) + 1; tulis('stat', STAT); RIWAYAT.unshift(p); RIWAYAT = RIWAYAT.slice(0, 60); tulis('riwayat', RIWAYAT); catatSkor(p); }
function ukur(p) {
  const s = p.pesan.filter(m => m.r === 'saya'), kata = s.reduce((a, m) => a + jumlahKata(m.t), 0), kor = s.reduce((a, m) => a + (m.koreksi || []).length, 0);
  const b = s.filter(m => m.dtk > 3), dtk = b.reduce((a, m) => a + m.dtk, 0), kb = b.reduce((a, m) => a + jumlahKata(m.t), 0);
  return { kata, kor, dtk, giliran: s.length, wpm: dtk > 15 ? Math.round(kb / dtk * 60) : 0, jeda: b.reduce((a, m) => a + m.jeda, 0) };
}
LAYAR.rangkum = id => {
  const p = RIWAYAT.find(x => x.id === id); if (!p) return kepala('');
  const u = ukur(p), i = p.inti;
  return `${kepala(p.judul)}<p class="redup">${e(p.tgl)}</p>
<div class="angka"><div><b>${u.kata}</b><span>${t('words said', 'kata diucapkan')}</span></div><div><b>${u.kor}</b><span>${t('fixes', 'perbaikan')}</span></div><div><b>${u.wpm || '-'}</b><span>${t('words a minute', 'kata per menit')}</span></div></div>
${kartuSkor(u)}
${u.wpm ? `<p class="kecil redup">${t(`Speed is a rough estimate. Long pauses while speaking: ${u.jeda}.`, `Kecepatan ini perkiraan kasar. Jeda panjang saat bicara: ${u.jeda}.`)}</p>` : ''}
${i ? `${i.puji ? `<p style="margin-top:20px">${e(i.puji)}</p>` : ''}<div class="inti"><h3>${e(i.judul)}</h3><p>${e(i.aturan)}</p>${i.contoh.map(c => `<p>${c.salah ? `<s class="redup">${e(c.salah)}</s><br>` : ''}<b>${e(c.benar)}</b></p>`).join('')}</div>
<button class="tbl" data-a="simpanInti" data-v="${p.id}" ${INTI.some(x => x.id === p.id) ? 'disabled' : ''}>${INTI.some(x => x.id === p.id) ? t('Saved', 'Tersimpan') : t('Save this takeaway', 'Simpan inti ini')}</button>
${i.soal ? `<h2>${t('Try it', 'Coba')}</h2><p>${e(i.soal.t)}</p><div class="pilih" id="soal">${i.soal.pilihan.map((x, n) => `<button data-a="jawabSoal" data-v="${n}" data-b="${i.soal.jawab}">${e(x)}</button>`).join('')}</div><p id="hasilSoal" role="status"></p>` : ''}
${i.ucap ? `<h2>${t('Say it aloud', 'Ucapkan')}</h2><p style="font-size:19px">${e(i.ucap)}</p><button class="tbl utama" data-a="latihUcap" data-v="${e(i.ucap)}">${t('Practise this sentence', 'Latih kalimat ini')}</button>` : ''}` : ''}
<h2>${t('All your answers', 'Semua jawabanmu')}</h2>${p.pesan.filter(m => m.r === 'saya').map(m => `<div class="kor"><p>${e(m.t)}</p>${(m.koreksi || []).map(k => `<p><s>${e(k.salah)}</s> <b>${e(k.benar)}</b></p>`).join('')}</div>`).join('')}
<button class="tbl" data-a="tab" data-v="beranda">${t('Back to start', 'Kembali ke awal')}</button>`;
};

// ---------- Latihan ----------
const JARAK = [0, 1, 3, 7, 14, 30];
const jatuh = () => KATA.filter(k => k.kapan <= Date.now());
LAYAR.latih = () => { const j = jatuh().length; return `<h1>${t('Practice', 'Latihan')}</h1>
<label class="isian">${t('Say a word or sentence', 'Ucapkan kata atau kalimat')}<small>${t('Works without the AI key. It checks whether your phone understands you, not how close your accent is.', 'Bisa tanpa kunci AI. Ini memeriksa apakah HP memahamimu, bukan seberapa mirip aksenmu.')}</small><input id="ucapan" type="text" maxlength="160" autocapitalize="off"></label><button class="tbl utama" data-a="latihKetik">${t('Practise', 'Latih')}</button>
<h2>${t('Difficult sounds', 'Bunyi yang sulit')}</h2><button class="jenis akad" data-a="ke" data-v="bunyi"><h3>${t('Train sounds', 'Latih bunyi')}</h3><span>${t('th, v, f, z, -ed and more. No AI key or quota needed.', 'th, v, f, z, -ed, dan lainnya. Tanpa kunci atau kuota AI.')}</span></button>
<h2>${t('How do I say...', 'Bagaimana bilang...')}</h2><textarea id="bilang" maxlength="500" style="min-height:84px" aria-label="${t('Write in Indonesian', 'Tulis dalam bahasa Indonesia')}"></textarea><button class="tbl" data-a="bilang">${t('Show me the English', 'Tampilkan bahasa Inggrisnya')}</button>
<h2>${t('Saved words', 'Kata tersimpan')}</h2>${KATA.length ? `<button class="tbl ${j ? 'utama' : ''}" data-a="ulas" ${j ? '' : 'disabled'}>${j ? t(`Review ${j} now`, `Ulas ${j} sekarang`) : t('Nothing due today', 'Tidak ada ulasan hari ini')}</button>${KATA.map(k => `<button class="baris" data-a="bukaKata" data-v="${e(k.w)}"><span>${e(k.w)}<small>${e(k.arti)}</small></span></button>`).join('')}` : `<p class="redup">${t('Tap any word Kuti says, then save it.', 'Ketuk kata apa pun yang diucapkan Kuti, lalu simpan.')}</p>`}
<h2>${t('Saved takeaways', 'Inti tersimpan')}</h2>${INTI.length ? INTI.map(x => `<div class="kor"><b>${e(x.judul)}</b><p>${e(x.aturan)}</p><button class="kecil redup" style="min-height:44px" data-a="hapusInti" data-v="${x.id}">${t('Remove', 'Hapus')}</button></div>`).join('') : `<p class="redup">${t('Finish a lesson to get one.', 'Selesaikan satu pelajaran untuk mendapatkannya.')}</p>`}`; };
LAYAR.ulas = o => { const k = jatuh()[0]; if (!k) return `${kepala(t('Review', 'Ulasan'))}<p>${t('All done. These words will come back later.', 'Selesai. Kata-kata ini akan muncul lagi nanti.')}</p><button class="tbl utama" data-a="mundur">${t('Back to practice', 'Kembali ke latihan')}</button>`;
  return `${kepala(t('Review', 'Ulasan'))}<div class="kartu-kata"><h1>${e(k.w)}</h1>${o ? `<p>${e(k.arti)}</p><p class="redup">${e(k.contoh)}</p>` : ''}<button class="tbl" data-a="ucap" data-v="${e(k.w)}">${t('Listen', 'Dengar')}</button></div>
${o ? `<div class="dua"><button class="tbl" data-a="nilai" data-v="0">${t('Forgot', 'Lupa')}</button><button class="tbl utama" data-a="nilai" data-v="1">${t('Knew it', 'Ingat')}</button></div>` : `<button class="tbl utama" data-a="balik">${t('Show meaning', 'Lihat arti')}</button>`}`; };
function lembarUcap(x) {
  lembar(`<h2 style="margin-top:0">${t('Say this', 'Ucapkan ini')}</h2><p style="font-size:21px" id="target">${e(x)}</p><div class="dua"><button class="tbl" data-a="ucap" data-v="${e(x)}">${t('Listen', 'Dengar')}</button><button class="tbl" data-a="ucapPelan" data-v="${e(x)}">${t('Slower', 'Pelan')}</button></div>
<div id="hasilUcap" role="status"></div><button class="tbl utama" id="rekam" data-a="rekam" data-v="${e(x)}">${t('Start speaking', 'Mulai bicara')}</button><button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`);
}
// Bandingkan kata per kata dengan urutan terpanjang yang sama (LCS).
function bandingkan(target, dengar) {
  const a = AI.rata(target).split(' ').filter(Boolean), b = AI.rata(dengar).split(' ').filter(Boolean);
  const m = Array.from({ length: a.length + 1 }, () => new Array(b.length + 1).fill(0));
  for (let i = a.length - 1; i >= 0; i--) for (let j = b.length - 1; j >= 0; j--) m[i][j] = a[i] === b[j] ? m[i + 1][j + 1] + 1 : Math.max(m[i + 1][j], m[i][j + 1]);
  const ok = []; let i = 0, j = 0;
  while (i < a.length) { if (j < b.length && a[i] === b[j]) { ok.push(true); i++; j++; } else if (j < b.length && m[i][j + 1] > m[i + 1][j]) j++; else { ok.push(false); i++; } }
  return { kata: a, ok, kena: ok.filter(Boolean).length };
}
const tombolDengar = b => { b.textContent = t('Wait...', 'Tunggu...'); };
const tombolSiap = b => { if (b.isConnected) { b.textContent = t('Speak now. Tap when done', 'Bicara sekarang. Ketuk bila selesai'); b.classList.add('rekam'); } };
const pesanSepi = d => (d.adaSuara ? t('I heard your voice, but the phone could not make out the words. Say the whole phrase at normal speed.', 'Suaramu terdengar, tetapi HP tidak mengenali katanya. Ucapkan frasa lengkap dengan kecepatan biasa.')
  : t('No sound came in. Wait for "Speak now", then start.', 'Tidak ada suara masuk. Tunggu "Bicara sekarang", lalu mulai.')) + (d.kode ? ' (' + d.kode + ')' : '');
function rekam(x, b) {
  if (Telinga.aktif) { b.disabled = true; return Telinga.cukup(); }
  tombolDengar(b);
  Telinga.mulai({ milik: 'lembar', sekali: true, siap: () => tombolSiap(b), selesai: (y, d) => {
    if (!$('#hasilUcap')) return; b.disabled = false; b.classList.remove('rekam'); b.textContent = t('Try again', 'Coba lagi'); if (d.batal) return;
    if (!y) { $('#hasilUcap').innerHTML = `<p>${e(pesanSepi(d))}</p>`; return; }
    const r = bandingkan(x, y), semua = r.kena === r.kata.length, alt = !semua && (d.alternatif || []).slice(1).some(z => { const q = bandingkan(x, z); return q.kena === q.kata.length; });
    $('#hasilUcap').innerHTML = `<p class="skor ${semua ? 'baik' : alt ? '' : 'buruk'}">${semua ? t('Clearly understood', 'Dipahami dengan jelas') : alt ? t('Almost: it was the second guess', 'Hampir: ini tebakan berikutnya') : t(`${r.kena} of ${r.kata.length} words understood`, `${r.kena} dari ${r.kata.length} kata dipahami`)}</p><p>${r.kata.map((w, i) => r.ok[i] ? e(w) : `<b style="color:var(--salah)">${e(w)}</b>`).join(' ')}</p>${semua ? '' : `<p class="redup">${t('Your phone heard:', 'HP-mu mendengar:')} ${e(y)}</p>`}`;
  } });
}
async function lembarKata(w, kalimat) {
  const ada = KATA.find(k => k.w.toLowerCase() === w.toLowerCase());
  const isi = k => `<h1 style="overflow-wrap:anywhere">${e(k.w)}</h1><p class="redup">${e(k.jenis)}</p><p><b>${e(k.arti)}</b></p><p>${e(k.en)}</p><p class="saran">${e(k.contoh)}</p><div class="dua"><button class="tbl" data-a="ucap" data-v="${e(k.w)}">${t('Listen', 'Dengar')}</button><button class="tbl" data-a="latihUcap" data-v="${e(k.w)}">${t('Say it', 'Ucapkan')}</button></div>`;
  if (ada) return lembar(isi(ada) + `<button class="tbl bahaya" data-a="hapusKata" data-v="${e(ada.w)}">${t('Remove word', 'Hapus kata')}</button><button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`);
  const kaki = `<div class="dua"><button class="tbl" data-a="ucap" data-v="${e(w)}">${t('Listen', 'Dengar')}</button><button class="tbl" data-a="latihUcap" data-v="${e(w)}">${t('Say it', 'Ucapkan')}</button></div>`;
  lembar(`<h1 id="kataIni">${e(w)}</h1><p class="redup">${t('Looking it up...', 'Mencari arti...')}</p>${kaki}`);
  try { const k = await AI.kata(S, w, kalimat); if (!$('#kataIni') || $('#kataIni').textContent !== w || $('#lembar').hidden) return;
    kataBaru = k; lembar(isi(k) + `<button class="tbl utama" data-a="simpanKata">${t('Save word', 'Simpan kata')}</button><button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`);
  } catch (x) { if ($('#kataIni') && !$('#lembar').hidden) lembar(`<h1>${e(w)}</h1><p>${e(galatTeks(x))}</p>${kaki}<button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`); }
}
let kataBaru = null;

// ---------- Kemajuan ----------
LAYAR.kemajuan = () => { const n = Object.values(STAT.hari).reduce((a, b) => a + b, 0), l = RIWAYAT.slice(0, 10).map(ukur), kt = l.reduce((a, x) => a + x.kata, 0), kr = l.reduce((a, x) => a + x.kor, 0), s = Object.entries(STAT.salah).sort((a, b) => b[1] - a[1]).slice(0, 5);
  return `<h1>${t('Progress', 'Kemajuan')}</h1><div class="angka"><div><b>${rentetan()}</b><span>${t('day streak', 'hari beruntun')}</span></div><div><b>${n}</b><span>${t('lessons', 'pelajaran')}</span></div><div><b>${STAT.kata}</b><span>${t('words said', 'kata diucapkan')}</span></div></div>
<h2>${t('Weekly scores', 'Skor mingguan')}</h2>${grafik()}
${kt > 50 ? `<p>${t(`In your last ${l.length} lessons: ${(kr / kt * 100).toFixed(1)} fixes for every 100 words. Lower is better.`, `Pada ${l.length} pelajaran terakhir: ${(kr / kt * 100).toFixed(1)} perbaikan tiap 100 kata. Makin kecil makin baik.`)}</p>` : ''}
${s.length ? `<h2>${t('Mistakes that come back', 'Kesalahan yang sering muncul')}</h2>${s.map(x => `<div class="baris"><span>${e(x[0])}</span><span class="redup">${x[1]}</span></div>`).join('')}` : ''}
<h2>${t('Past lessons', 'Pelajaran lalu')}</h2>${RIWAYAT.length ? RIWAYAT.map(p => `<button class="baris" data-a="rangkum" data-v="${p.id}"><span>${e(p.judul)}<small>${e(p.tgl)}</small></span></button>`).join('') : `<p class="redup">${t('Your finished lessons will be listed here.', 'Pelajaran yang selesai akan muncul di sini.')}</p>`}`; };

// ---------- Setelan ----------
LAYAR.setelan = () => { let v = []; try { v = JSON.parse(HP.suara()); } catch (x) { /* tanpa daftar */ }
  const kode = S.aksen === 'en-GB' ? /(GB|GBR)/i : /(US|USA)/i; v = v.filter(x => kode.test(x.bahasa)).sort((a, b) => b.mutu - a.mutu).slice(0, 14);
  return `<h1>${t('Settings', 'Setelan')}</h1>
<h2>AI</h2><button class="baris" data-a="ke" data-v="kunci"><span>${S.model ? t('Connected', 'Tersambung') : t('Not connected', 'Belum tersambung')}<small>${S.model ? ({ gemini: 'Google Gemini', groq: 'Groq', openrouter: 'OpenRouter' })[S.penyedia] : t('Add a free key', 'Isi kunci gratis')}</small></span></button>
${S.daftar.length ? `<label class="isian">${t('Model', 'Model')}<small>${t('If its free limit runs out, the next ones are tried.', 'Bila batas gratisnya habis, model berikutnya dicoba.')}</small><select data-s="model">${S.daftar.map(m => `<option ${m === S.model ? 'selected' : ''}>${e(m)}</option>`).join('')}</select></label>` : ''}
<h2>${t('Lessons', 'Pelajaran')}</h2><label class="isian" style="margin-top:0">${t('Level', 'Level')}</label>${pilihLevel()}
<label class="isian">${t('Answers per lesson', 'Jawaban per pelajaran')}</label>${pilih('panjang', [[6, '6'], [12, '12'], [20, '20']], S.panjang)}
<label class="isian">${t('Interests', 'Minat')}</label><div class="pilih">${ISI.minat.map(x => `<button data-a="minat" data-v="${x[0]}" aria-pressed="${S.minat.includes(x[0])}">${dua(x)}</button>`).join('')}</div>
<label class="isian">${t('Explain mistakes in', 'Jelaskan kesalahan dalam')}</label>${pilih('jelas', [['id', 'Indonesia'], ['en', 'English']], S.jelas)}
<label class="isian">${t('Hands-free', 'Bebas tangan')}<small>${t('Kuti listens by itself after speaking and sends when you pause.', 'Kuti langsung mendengarkan setelah bicara, dan mengirim saat kamu berhenti.')}</small></label>${pilih('bebas', [[false, t('Off', 'Mati')], [true, t('On', 'Nyala')]], S.bebas)}
<label class="isian">${t('Check my text before sending', 'Periksa teks sebelum dikirim')}</label>${pilih('periksa', [[false, t('Off', 'Mati')], [true, t('On', 'Nyala')]], S.periksa)}
<label class="isian">${t('Listening mode: blur Kuti\'s text', 'Mode menyimak: samarkan teks Kuti')}</label>${pilih('tutupTeks', [[false, t('Off', 'Mati')], [true, t('On', 'Nyala')]], !!S.tutupTeks)}
<h2>${t('Voice', 'Suara')}</h2>${pilih('aksen', [['en-US', t('American', 'Amerika')], ['en-GB', t('British', 'Inggris (UK)')]], S.aksen)}
${v.length ? `<label class="isian">${t('Kuti\'s voice', 'Suara Kuti')}<select data-s="suara"><option value="">${t('Phone default', 'Bawaan HP')}</option>${v.map((x, i) => `<option value="${e(x.nama)}" ${x.nama === S.suara ? 'selected' : ''}>${t('Voice', 'Suara')} ${i + 1}${x.daring ? ' (online)' : ''}</option>`).join('')}</select></label>` : ''}
<label class="isian">${t('Speed', 'Kecepatan')}</label>${pilih('laju', [[0.75, t('Slow', 'Pelan')], [0.95, t('Normal', 'Normal')], [1.1, t('Fast', 'Cepat')]], S.laju)}
<button class="tbl" data-a="ucap" data-v="Hello, I am Kuti. Shall we talk?">${t('Test the voice', 'Coba suara')}</button><button class="tbl" data-a="suaraHP">${t('Phone voice settings', 'Setelan suara HP')}</button>
<h2>${t('Display', 'Tampilan')}</h2>${pilih('bhs', [['en', 'English'], ['id', 'Indonesia']], S.bhs)}${pilih('tema', [['auto', t('Automatic', 'Otomatis')], ['terang', t('Light', 'Terang')], ['gelap', t('Dark', 'Gelap')]], S.tema)}
<h2>${t('About', 'Tentang')}</h2><button class="baris" data-a="ke" data-v="tentang"><span>PY-Speak ${e(HP.versi())}<small>${t('Updates, QRIS and privacy', 'Pembaruan, QRIS, dan privasi')}</small></span></button>
<button class="tbl bahaya" data-a="hapusTanya">${t('Delete all my data', 'Hapus semua dataku')}</button>`; };

// ---------- Tindakan ----------
const nilai = q => { const x = $(q); return x ? x.value.trim() : ''; };
const wajib = q => { const v = nilai(q); if (!v) { pesan(t('Fill this in first.', 'Isi dulu bagian ini.')); $(q).focus(); } return v; };
const tunggui = async (b, teks, f) => { const a = b.textContent; b.disabled = true; b.textContent = teks; try { await f(); } catch (x) { pesan(galatTeks(x)); } if (b.isConnected) { b.disabled = false; b.textContent = a; } };
const A = {
  tab: v => buka(v), ke: v => buka(v), mundur, tutup: tutupLembar, izinMik: () => { tutupLembar(); HP.izinMik(); }, suaraHP: () => HP.setelanSuara(),
  nanti: () => { setel({ mulai: true }); buka('beranda'); },
  bukaKunci: () => HP.buka(S.penyedia === 'gemini' ? 'https://aistudio.google.com/apikey' : 'https://console.groq.com/keys'),
  masuk: () => { tungguMasuk = 'balik'; gambar(); HP.masuk(false); }, masukKode: () => { tungguMasuk = 'kode'; gambar(); HP.masuk(true); },
  masukBatal: () => { tungguMasuk = ''; HP.batalMasuk(); gambar(); },
  kirimKode: (v, b) => { const x = wajib('#kodeMasuk'); if (x) { b.disabled = true; b.textContent = t('Connecting...', 'Menyambungkan...'); HP.tukarKode(x); } },
  gantiKunci: () => { gantiKunci = true; gambar(); }, tempelKunci: () => HP.tempel(),
  cekKunci: (v, b) => tunggui(b, t('Testing...', 'Menguji...'), async () => {
    const k = nilai('#kunci').replace(/\s+/g, ''), py = S.penyedia;
    if (!k && !HP.keadaanKunci(py)) return pesan(t('Paste the key first.', 'Tempel kuncinya dulu.'));
    if (k && !HP.simpanKunci(py, k)) return pesan(t('This phone could not store the key.', 'HP ini gagal menyimpan kunci.'));
    const l = await AI.model(py), m = await AI.uji(py, l); if (S.penyedia !== py) return;
    const awal = !S.mulai; gantiKunci = false; setel({ daftar: l, model: m, mulai: true }); pesan(t('Connected.', 'Tersambung.')); awal ? buka('beranda') : mundur();
  }),
  atur: (v, b) => { const k = b.dataset.k, x = v === 'true' ? true : v === 'false' ? false : ['panjang', 'laju'].includes(k) ? Number(v) : v, o = { [k]: x };
    if (k === 'penyedia') { gantiKunci = false; if (tungguMasuk) { tungguMasuk = ''; HP.batalMasuk(); } }
    if (k === 'penyedia' && x !== S.penyedia) { const lama = Object.assign({}, S.per, { [S.penyedia]: { model: S.model, daftar: S.daftar } }), b2 = lama[x] || { model: '', daftar: [] }; Object.assign(o, { per: lama, model: b2.model, daftar: b2.daftar }); } if (k === 'aksen') o.suara = '';
    setel(o); if (k === 'tema') tema(); const y = $('#layar').scrollTop; gambar(); $('#layar').scrollTop = y; },
  minat: (v, b) => { setel({ minat: S.minat.includes(v) ? S.minat.filter(x => x !== v) : S.minat.concat(v) }); b.setAttribute('aria-pressed', S.minat.includes(v)); },
  lanjutkan: () => { buka('obrol'); if (!sibuk && (!P.pesan.length || P.pesan[P.pesan.length - 1].r === 'saya')) balas(); },
  bebas: () => mulaiPelajaran({ jenis: 'bebas', judul: 'Free talk' }),
  mulaiTopik: () => { const v = wajib('#topik'); if (v) mulaiPelajaran({ jenis: 'klasik', judul: v }); },
  topik: v => mulaiPelajaran({ jenis: 'klasik', judul: ISI.topik[v][0] }),
  peran: v => { const x = ISI.peran[v]; mulaiPelajaran({ jenis: 'peran', judul: dua(x.j), situasi: x.s, aku: x.a, guru: x.g }); },
  peranSendiri: () => { const s = wajib('#situasi'); if (s) mulaiPelajaran({ jenis: 'peran', judul: s.slice(0, 40), situasi: s, aku: nilai('#aku') || 'a person in this situation', guru: nilai('#guru') || 'the other person' }); },
  akademik: v => { const x = ISI.akademik[v], r = nilai('#riset'); setel({ riset: r }); mulaiPelajaran({ jenis: 'akademik', judul: dua(x.j), situasi: x.s, aku: x.a, guru: x.g, riset: r }); },
  bacaan: v => buka('teks', ISI.bacaan[v]),
  buatBacaan: (v, b) => { const x = wajib('#bahas'); if (x) tunggui(b, t('Writing...', 'Menulis...'), async () => { const a = await AI.artikel(S, x); if (layarKini[0] === 'bacaan') buka('teks', a); }); },
  tempelBacaan: () => { const x = wajib('#tempel'); if (x) buka('teks', { j: x.split(/\s+/).slice(0, 6).join(' ') + '...', t: x }); },
  bacakan: (v, b) => { if (Mulut.kini) { Mulut.diam(); b.textContent = t('Read it to me', 'Bacakan'); } else { b.textContent = t('Stop', 'Berhenti'); Mulut.ucap(layarKini[1].t.slice(0, 3900), 0, () => { b.textContent = t('Read it to me', 'Bacakan'); }); } },
  bahasBacaan: () => { const b = layarKini[1]; mulaiPelajaran({ jenis: 'baca', judul: b.j, bacaan: b.t.slice(0, 5000) }); },
  kata: (v, b) => { const k = b.closest('.kata,p'); if (k.classList.contains('tutup')) return; lembarKata(b.textContent, k.textContent.slice(0, 400)); },
  mik: () => Telinga.aktif ? Telinga.cukup() : dengarkan(),
  ketik: () => { if (Telinga.aktif) Telinga.batal(); mengetik = true; kendali(); $('#ketikan').focus(); }, pakaiMik: () => { draf = nilai('#ketikan'); mengetik = false; kendali(); },
  kirimKetik: () => { const x = nilai('#ketikan'); if (x) kirimSaya(x, P.ukur); },
  cobaLagi: () => balas(), akhiri: () => { tutupLembar(); akhiri(); }, tambah: () => { P.batas += 6; tulis('jalan', P); isiObrol(); },
  akhiriTanpa: () => { const p = P; p.selesai = true; selesaikan(p); P = null; tulis('jalan', null); buka('rangkum', p.id, true); },
  ulang: (v, b) => Mulut.ucap(P.pesan[b.dataset.i].t), pelan: (v, b) => Mulut.ucap(P.pesan[b.dataset.i].t, 0.65),
  arti: (v, b) => { const m = P.pesan[b.dataset.i]; if (S.tutupTeks && !m.buka) m.buka = true; else m.lihat = !m.lihat; const a = $('#alur'), y = a.scrollTop; b.closest('.guru').outerHTML = gelembung(m, b.dataset.i); a.scrollTop = y; },
  lihatKor: (v, b) => lembarKoreksi(P.pesan[b.dataset.i]),
  bantu: () => { if (Telinga.aktif) Telinga.batal(); const g = P.pesan.filter(m => m.r === 'guru').pop(); lembar(`<h2 style="margin-top:0">${t('Help me answer', 'Bantu jawab')}</h2>${g && g.saran ? `<p class="saran">${e(g.saran)}</p><button class="tbl" data-a="ucap" data-v="${e(g.saran)}">${t('Listen', 'Dengar')}</button><p class="kecil redup">${t('Change it to fit you, then say it aloud.', 'Sesuaikan dengan dirimu, lalu ucapkan.')}</p>` : ''}<label class="isian">${t('Write it in Indonesian', 'Tulis dalam bahasa Indonesia')}<textarea id="bilang" maxlength="500" style="min-height:76px"></textarea></label><div id="hasilBilang"></div><button class="tbl utama" data-a="bilang">${t('Show me the English', 'Tampilkan bahasa Inggrisnya')}</button><button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`); },
  bilang: (v, b) => { const x = wajib('#bilang'); if (x) tunggui(b, t('Translating...', 'Menerjemahkan...'), async () => { const o = await AI.bilang(S, x), h = `<div class="alami"><p style="font-size:19px;margin:0">${e(o.en)}</p>${o.catatan ? `<p class="redup">${e(o.catatan)}</p>` : ''}</div><div class="dua"><button class="tbl" data-a="ucap" data-v="${e(o.en)}">${t('Listen', 'Dengar')}</button><button class="tbl" data-a="latihUcap" data-v="${e(o.en)}">${t('Say it', 'Ucapkan')}</button></div>`;
    if ($('#hasilBilang') && !$('#lembar').hidden) $('#hasilBilang').innerHTML = h; else if (layarKini[0] === 'latih') lembar(h + `<button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`); }); },
  menuObrol: () => { if (Telinga.aktif) Telinga.batal(); lembar(`<h2 style="margin-top:0">${e(P.judul)}</h2>${pilihMenu()}<button class="tbl utama" data-a="akhiri" ${sibuk ? 'disabled' : ''}>${t('Finish now', 'Selesaikan sekarang')}</button><button class="tbl bahaya" data-a="buang">${t('Discard this lesson', 'Buang pelajaran ini')}</button><button class="tbl" data-a="tutup">${t('Close', 'Tutup')}</button>`); },
  gantiBebas: () => { setel({ bebas: !S.bebas }); tutupLembar(); kendali(); }, gantiTopik: () => { const x = wajib('#topikBaru'); if (!x || sibuk) return; P.judul = x; if (P.jenis === 'baca') P.jenis = 'klasik'; tutupLembar(); $('.kepala h3').textContent = x; mengetik = false; kirimSaya("Let's talk about something else: " + x); },
  buang: () => { urut++; sibuk = false; P = null; tulis('jalan', null); buka('beranda'); },
  ucap: v => Mulut.ucap(v), ucapPelan: v => Mulut.ucap(v, 0.6), latihUcap: v => lembarUcap(v), latihKetik: () => { const v = wajib('#ucapan'); if (v) lembarUcap(v); }, rekam: (v, b) => rekam(v, b),
  simpanKata: () => { if (!KATA.some(k => k.w === kataBaru.w)) { KATA.unshift(Object.assign({ kotak: 0, kapan: Date.now() }, kataBaru)); tulis('kata', KATA); } tutupLembar(); pesan(t('Word saved.', 'Kata disimpan.')); if (layarKini[0] === 'latih') gambar(); },
  bukaKata: v => lembarKata(v, ''), hapusKata: v => { KATA = KATA.filter(k => k.w !== v); tulis('kata', KATA); tutupLembar(); if (layarKini[0] === 'latih') gambar(); },
  ulas: () => buka('ulas'), balik: () => { layarKini = ['ulas', 1]; gambar(); },
  nilai: v => { const k = jatuh()[0]; k.kotak = v === '1' ? Math.min(5, k.kotak + 1) : 0; k.kapan = Date.now() + (v === '1' ? JARAK[k.kotak] * 864e5 : 6e5); tulis('kata', KATA); layarKini = ['ulas']; gambar(); },
  rangkum: v => buka('rangkum', Number(v)),
  simpanInti: (v, b) => { const p = RIWAYAT.find(x => x.id === Number(v)); INTI.unshift({ id: p.id, judul: p.inti.judul, aturan: p.inti.aturan }); tulis('inti', INTI); b.disabled = true; b.textContent = t('Saved', 'Tersimpan'); },
  hapusInti: v => { INTI = INTI.filter(x => x.id !== Number(v)); tulis('inti', INTI); gambar(); },
  jawabSoal: (v, b) => { const ok = v === b.dataset.b; $('#hasilSoal').innerHTML = ok ? `<b style="color:var(--benar)">${t('Correct', 'Benar')}</b>` : `<b style="color:var(--salah)">${t('Not yet. Try another.', 'Belum tepat. Coba yang lain.')}</b>`; b.parentNode.querySelectorAll('button').forEach(x => x.setAttribute('aria-pressed', x === b)); },
  hapusTanya: () => lembar(`<h2 style="margin-top:0">${t('Delete everything?', 'Hapus semuanya?')}</h2><p>${t('Lessons, saved words, settings and API keys on this phone will be removed. This cannot be undone.', 'Pelajaran, kata, setelan, dan kunci API di HP ini akan dihapus. Tidak bisa dibatalkan.')}</p><button class="tbl bahaya" data-a="hapusYa">${t('Delete all my data', 'Hapus semua dataku')}</button><button class="tbl" data-a="tutup">${t('Keep it', 'Jangan hapus')}</button>`),
  hapusYa: () => { HP.hapusSemua(); location.reload(); }
};
const pilihMenu = () => (['klasik', 'bebas', 'baca'].includes(P.jenis) ? `<label class="isian">${t('Change topic', 'Ganti topik')}<input id="topikBaru" type="text" maxlength="120"></label><button class="tbl" data-a="gantiTopik" ${sibuk ? 'disabled' : ''}>${t('Switch', 'Ganti')}</button>` : '') + `<button class="tbl" data-a="gantiBebas">${S.bebas ? t('Turn hands-free off', 'Matikan bebas tangan') : t('Turn hands-free on', 'Nyalakan bebas tangan')}</button>`;
document.addEventListener('click', ev => { const b = ev.target.closest('[data-a]'); if (!b || b.disabled) return; const f = A[b.dataset.a]; if (f) f(b.dataset.v, b); });
document.addEventListener('change', ev => { const k = ev.target.dataset && ev.target.dataset.s; if (k) setel({ [k]: ev.target.value }); });
$('#tirai').addEventListener('click', tutupLembar);

tema(); layarKini = [S.mulai ? 'beranda' : 'sambut']; // digambar pertama kali oleh depan.js

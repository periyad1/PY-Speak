'use strict';
// Halaman sambutan, beranda, Tentang (QRIS), dan pembaruan. Dimuat terakhir.
const KALIMAT = ['Could you say that again, please?', 'I would love to hear your opinion.', 'It depends on the situation.', 'Let me give you an example.', 'I see your point, but I disagree.', 'What I mean is quite simple.', 'I have been learning a lot lately.', 'That reminds me of something.', 'I am not sure, but I can find out.', 'Thank you for asking that question.', 'We still have a long way to go.', 'I used to live near the beach.', 'Let us look at the results together.', 'I will get back to you tomorrow.'];
const kalimatHari = () => KALIMAT[Math.floor(tglDari(hariIni()).getTime() / 864e5 + 1) % KALIMAT.length];
// Contoh koreksi: [sebelum, salah, sesudah, benar, sesudah versi benar]
const CONTOH = [['I ', 'am teaching since', ' ten years.', 'have been teaching for', ' ten years.'], ['I ', 'very like', ' this food.', 'really like', ' this food.'], ['He ', 'explain me the problem', '.', 'explained the problem to me', '.']];
let demoWaktu = null;
function demo(i, fase) {
  clearTimeout(demoWaktu); const d = $('#demo'); if (!d) return;
  const c = CONTOH[i], tenang = matchMedia('(prefers-reduced-motion:reduce)').matches;
  d.innerHTML = fase < 2 ? `${c[0]}<span class="${fase ? 'sal' : ''}">${c[1]}</span>${c[2]}` : `${c[0]}<span class="ben">${c[3]}</span>${c[4]}`;
  d.className = 'ucapan f' + fase; const k = $('#kuti-besar .kuti'); if (k) k.setAttribute('class', 'kuti ' + (fase === 2 ? 'senang' : fase === 1 ? 'pikir' : 'dengar'));
  if (tenang && fase === 2) return;
  demoWaktu = setTimeout(() => demo(fase === 2 ? (i + 1) % CONTOH.length : i, (fase + 1) % 3), [1700, 1300, 2600][fase]);
}
LAYAR.sambut = () => `<div class="pentas"><div class="bhs">${[['en', 'English'], ['id', 'Indonesia']].map(x => `<button data-a="atur" data-k="bhs" data-v="${x[0]}" aria-pressed="${S.bhs === x[0]}">${x[1]}</button>`).join('')}</div>
<div id="kuti-besar">${kuti('dengar', 190)}</div><p id="demo" class="ucapan" aria-hidden="true"></p></div>
<div class="ajak"><h1>${t('Speak first.<br>Get it right as you go.', 'Bicara dulu.<br>Benarnya sambil jalan.')}</h1>
<p>${t('Talk with Kuti in English, see what to fix, and say it better.', 'Mengobrol dengan Kuti dalam bahasa Inggris, lihat yang perlu diperbaiki, lalu ucapkan lebih baik.')}</p>
<button class="tbl utama" data-a="ke" data-v="cobaDulu">${t('Try one sentence', 'Coba satu kalimat')}</button>
<button class="tbl" data-a="ke" data-v="${S.mulai ? 'beranda' : 'siapkan'}">${S.mulai ? t('Go to my lessons', 'Ke pelajaranku') : t('Set up my lessons', 'Siapkan pelajaranku')}</button></div>
<ul class="alasan"><li>${gbr('sidang')}<span><b>${t('Practise before it counts', 'Berlatih sebelum tampil')}</b>${t('Interviews, conference questions, your thesis defense.', 'Wawancara, tanya jawab konferensi, sidang tesis.')}</span></li>
<li>${gbr('bunyi')}<span><b>${t('Made for Indonesian speakers', 'Dibuat untuk penutur Indonesia')}</b>${t('Train th, v, f and -ed. Mistakes explained in Indonesian.', 'Latih th, v, f, dan -ed. Kesalahan dijelaskan dalam bahasa Indonesia.')}</span></li>
<li>${gbr('gratis')}<span><b>${t('No subscription', 'Tanpa langganan')}</b>${t('Sign in to a free AI service and talk, within its daily limit.', 'Masuk ke layanan AI gratis lalu mengobrol, sesuai batas hariannya.')}</span></li></ul>`;
LAYAR.cobaDulu = () => { const x = 'Nice to meet you. I want to speak English with confidence.';
  return `${kepala(t('Say it out loud', 'Ucapkan keras-keras'))}<div id="kuti-besar" style="text-align:center">${kuti('', 130)}</div><p class="besar">${x}</p>
<button class="tbl" data-a="ucap" data-v="${x}">${t('Listen first', 'Dengar dulu')}</button><div id="hasilUcap" role="status"></div>
<button class="tbl utama" id="rekam" data-a="rekam" data-v="${x}">${t('Start speaking', 'Mulai bicara')}</button>
<button class="tbl" data-a="ke" data-v="${S.mulai ? 'beranda' : 'siapkan'}">${S.mulai ? t('Go to my lessons', 'Ke pelajaranku') : t('Continue', 'Lanjut')}</button>
<p class="kecil redup">${t('No key needed here. Your phone turns speech into text and compares it with the sentence.', 'Di sini tidak perlu kunci. HP mengubah suara menjadi teks lalu membandingkannya dengan kalimat ini.')}</p>`; };
LAYAR.siapkan = () => `${kepala(t('Make it yours', 'Sesuaikan untukmu'))}
<label class="isian" style="margin-top:0">${t('Your level', 'Levelmu')}</label>${pilihLevel()}
<label class="isian">${t('Accent', 'Aksen')}</label>${pilih('aksen', [['en-US', t('American', 'Amerika')], ['en-GB', t('British', 'Inggris (UK)')]], S.aksen)}
<label class="isian">${t('Explain mistakes in', 'Jelaskan kesalahan dalam')}</label>${pilih('jelas', [['id', 'Indonesia'], ['en', 'English']], S.jelas)}
<button class="tbl utama" style="margin-top:26px" data-a="ke" data-v="kunci">${t('Next: connect the free AI', 'Lanjut: sambungkan AI gratis')}</button>`;

// Gambar kecil buatan sendiri, memakai bentuk tanda kutip Kuti.
const GBR = {
  obrol: '<path d="M6 10h34a6 6 0 016 6v14a6 6 0 01-6 6H22l-10 9v-9H6z" class="a"/><path d="M58 28a6 6 0 016 6v14a6 6 0 01-6 6h-2v8l-9-8H34a6 6 0 01-6-6v-7h13a10 10 0 0010-10v-3z" class="b"/>',
  peran: '<path d="M8 14c10 5 20 5 30 0v18c0 11-7 17-15 17S8 43 8 32z" class="a"/><path d="M34 26c9 4 18 4 28 0v16c0 11-6 17-14 17s-14-6-14-17z" class="b"/><path d="M16 27h5M27 27h4M17 37q6 5 12 0M41 38h4M52 38h4M42 51q6-5 12 0" class="g"/>',
  baca: '<path d="M34 18C26 11 16 10 6 12v38c10-2 20-1 28 6z" class="a"/><path d="M36 18c8-7 18-8 28-6v38c-10-2-20-1-28 6z" class="b"/><path d="M13 23q8-1 14 3M13 33q8-1 14 3M43 26q6-4 14-3" class="g"/>',
  sidang: '<path d="M35 8L4 22l31 14 31-14z" class="a"/><path d="M16 32v14c10 9 28 9 38 0V32l-19 9z" class="b"/><path d="M61 25v20" class="t"/>',
  bebas: '<path d="M8 40V28M20 50V18M32 44V26M44 56V12M56 44V26" class="s"/><path d="M65 38v-6" class="s2"/>',
  bunyi: '<path d="M30 58c-8 0-9-8-9-14 0-5-7-8-7-18C14 14 23 6 34 6s20 8 20 19c0 12-12 14-12 22 0 7-4 11-12 11z" class="a"/><path d="M26 27c0-6 4-9 9-9s8 4 8 8c0 6-9 7-9 14" class="g"/>',
  gratis: '<circle cx="24" cy="30" r="16" class="a"/><path d="M38 26h26v9h-5v8h-9v-8H38z" class="b"/><circle cx="22" cy="30" r="5" class="l"/>'
};
function gbr(n) { return `<svg class="gbr" viewBox="0 0 70 66" aria-hidden="true">${GBR[n]}</svg>`; }
LAYAR.beranda = () => {
  const r = rentetan(), sudah = STAT.hari[hariIni()], j = new Date().getHours(), k = kalimatHari();
  const sapa = j < 11 ? t('Good morning', 'Selamat pagi') : j < 15 ? t('Good afternoon', 'Selamat siang') : j < 18 ? t('Good afternoon', 'Selamat sore') : t('Good evening', 'Selamat malam');
  const s0 = tglDari(senin(new Date())), nm = S.bhs === 'id' ? 'SSRKJSM' : 'MTWTFSS';
  const hari = [0, 1, 2, 3, 4, 5, 6].map(i => { const d = new Date(s0); d.setDate(d.getDate() + i); const h = hariIni(d); return `<li class="${STAT.hari[h] ? 'isi' : ''} ${h === hariIni() ? 'kini' : ''}"><i></i>${nm[i]}</li>`; }).join('');
  const kotak = (g, a, jd, ds, c) => `<button class="ubin ${c || ''}" ${a}>${gbr(g)}<h3>${jd}</h3><span>${ds}</span></button>`;
  return `<div class="muka"><div class="muka-atas"><div><p>${sapa}</p><h1>${sudah ? t('You showed up today. One more?', 'Hari ini sudah latihan. Sekali lagi?') : t('What shall we talk about?', 'Mau mengobrol tentang apa?')}</h1></div>${kuti(sudah ? 'senang' : 'kedip', 112)}</div>
<ul class="pekan" aria-label="${t(`${r} day streak`, `Rentetan ${r} hari`)}">${hari}</ul></div>
${P && !P.selesai ? `<button class="lanjut" data-a="lanjutkan"><span><b>${t('Continue', 'Lanjutkan')}</b><br>${e(P.judul)}</span><span>${t('Open', 'Buka')}</span></button>` : ''}
${S.model ? '' : `<button class="jenis akad" style="margin-top:20px" data-a="ke" data-v="kunci"><h3>${t('Connect the free AI', 'Sambungkan AI gratis')}</h3><span>${t('Lessons need this once. Sounds and today\'s sentence work without it.', 'Pelajaran membutuhkannya, cukup sekali. Latihan bunyi dan kalimat hari ini bisa tanpa ini.')}</span></button>`}
<div class="harian"><p>${t('Today\'s sentence', 'Kalimat hari ini')}</p><h2>${e(k)}</h2><button class="tbl utama" data-a="latihUcap" data-v="${e(k)}">${t('Say it', 'Ucapkan')}</button></div>
<div class="ubin2">${kotak('obrol', 'data-a="ke" data-v="topik"', t('Conversation', 'Percakapan'), t('Pick a topic', 'Pilih topik'), 'kuning')}
${kotak('peran', 'data-a="ke" data-v="peran"', t('Role-play', 'Bermain peran'), t('Interview, airport', 'Wawancara, bandara'), 'merah')}
${kotak('baca', 'data-a="ke" data-v="bacaan"', t('Read and talk', 'Baca lalu bahas'), t('Text, then discuss', 'Teks, lalu diskusi'), 'hijau')}
${kotak('sidang', 'data-a="ke" data-v="akademik"', t('Academic', 'Akademik'), t('Defense, Q&A', 'Sidang, tanya jawab'), 'ungu')}
${kotak('bunyi', 'data-a="ke" data-v="bunyi"', t('Sounds', 'Bunyi'), t('th, v, f, -ed', 'th, v, f, -ed'), 'ungu')}
${kotak('bebas', 'data-a="bebas"', t('Free talk', 'Mengobrol bebas'), t('No topic, no end', 'Tanpa topik dan batas'), 'kuning')}</div>`;
};

// ---------- Tentang, QRIS, pembaruan ----------
LAYAR.tentang = () => `${kepala(t('About', 'Tentang'))}<div style="text-align:center">${kuti('kedip', 120)}<h2 style="margin:10px 0 0">PY-Speak ${e(HP.versi())}</h2><p style="margin-top:4px">${t('Made by Periyadi', 'Dibuat oleh Periyadi')}</p></div>
<button class="tbl utama" data-a="cekBaru">${t('Check for updates', 'Cek pembaruan')}</button>
<button class="tbl" data-a="github">${t('Open on GitHub', 'Buka di GitHub')}</button><button class="tbl" data-a="ke" data-v="sambut">${t('See the welcome page', 'Lihat halaman sambutan')}</button>
<h2>${t('Support PY-Speak', 'Dukung PY-Speak')}</h2><p>${t('Any amount helps, and it is entirely optional.', 'Nominal bebas dan sepenuhnya sukarela. Terima kasih!')}</p>
<img class="qris" src="qris.png" alt="QRIS"><p class="kecil redup" style="text-align:center">${t('Scan with DANA, GoPay, OVO, ShopeePay or mobile banking.', 'Pindai dengan DANA, GoPay, OVO, ShopeePay, atau m-banking.')}</p>
<button class="tbl" data-a="simpanQris">${t('Save QRIS to gallery', 'Simpan QRIS ke galeri')}</button><p class="kecil redup">${t('On this same phone: save it, then choose the picture inside your payment app. Check the recipient name before you pay.', 'Membayar dari HP yang sama: simpan dulu, lalu pilih gambarnya di aplikasi pembayaranmu. Periksa nama penerima sebelum membayar.')}</p>
<h2>${t('Your privacy', 'Privasimu')}</h2><p class="kecil redup">${t('Your lessons, words and settings stay on this phone. What you say in a lesson is sent as text to the AI provider you chose. Speech is turned into text by your phone\'s speech service, which may use the internet. The update check only asks GitHub for the latest version.', 'Pelajaran, kata, dan setelan tersimpan di HP ini. Ucapanmu saat pelajaran dikirim sebagai teks ke penyedia AI pilihanmu. Suara diubah menjadi teks oleh layanan suara HP, yang mungkin memakai internet. Cek pembaruan hanya menanyakan versi terbaru ke GitHub.')}</p>
<p class="kecil redup">${t('Fonts: Bricolage Grotesque and Atkinson Hyperlegible, SIL Open Font License.', 'Huruf: Bricolage Grotesque dan Atkinson Hyperlegible, SIL Open Font License.')}</p>`;
const lebihBaru = (a, b) => { const p = v => String(v).split('-')[0].split('.').map(x => parseInt(x, 10) || 0), x = p(a), y = p(b); for (let i = 0; i < 3; i++) if ((x[i] || 0) !== (y[i] || 0)) return (x[i] || 0) > (y[i] || 0); return false; };
let BARU = baca('baru', { cek: 0, lewati: '' }), tombolCek = null;
function terimaRilis(d) {
  if (tombolCek && tombolCek.isConnected) { tombolCek.disabled = false; tombolCek.textContent = t('Check for updates', 'Cek pembaruan'); }
  if (d.status === 200) { BARU.cek = Date.now(); tulis('baru', BARU); }
  const ada = d.status === 200 && lebihBaru(d.versi, HP.versi());
  if (!ada) { if (d.manual) pesan(d.status === 200 ? t('You have the latest version.', 'Sudah versi terbaru.') : d.status === 404 ? t('No release has been published yet.', 'Belum ada rilis yang diterbitkan.') : t('Could not reach GitHub. Try again later.', 'Tidak bisa menghubungi GitHub. Coba lagi nanti.')); return; }
  // Otomatis: jangan menyela pelajaran atau lembar yang terbuka.
  if (!d.manual && (BARU.lewati === d.versi || layarKini[0] !== 'beranda' || !$('#lembar').hidden)) return;
  const c = String(d.catatan || '').split('**Pasang')[0].replace(/[*#`]/g, '').trim().slice(0, 900);
  lembar(`<h2 style="margin-top:0">${t('Update available', 'Ada pembaruan')}: ${e(d.versi)}</h2><p class="redup">${t('Installed', 'Terpasang')}: ${e(HP.versi())}</p>${c ? `<p style="white-space:pre-line">${e(c)}</p>` : ''}<p class="kecil redup">${t('The APK goes to your Downloads folder. Tap it there to install; your data stays.', 'APK diunduh ke folder Unduhan. Ketuk di sana untuk memasang; datamu tetap ada.')}</p>
<button class="tbl utama" data-a="unduhBaru">${t('Download', 'Unduh')}</button><button class="tbl" data-a="${d.manual ? 'tutup' : 'lewatiBaru'}" data-v="${e(d.versi)}">${d.manual ? t('Later', 'Nanti') : t('Skip this version', 'Lewati versi ini')}</button>`);
}
async function terimaMasuk(d) {
  tungguMasuk = '';
  if (!d.ok) { if (layarKini[0] === 'kunci') gambar(); return pesan({ ditolak: t('Sign-in was not approved.', 'Permintaan masuk tidak disetujui.'), habis: t('Sign-in took too long. Try again.', 'Waktu masuk habis. Coba lagi.'), kode: t('That code is wrong or expired. Start over.', 'Kode salah atau kedaluwarsa. Ulangi dari awal.'), browser: t('Could not open a browser.', 'Browser tidak bisa dibuka.'), simpan: t('This phone could not store the key.', 'HP ini gagal menyimpan kunci.') }[d.galat] || t('Could not reach OpenRouter. Try again.', 'Tidak bisa menghubungi OpenRouter. Coba lagi.')); }
  gantiKunci = false; if (S.penyedia !== 'openrouter') return; // pengguna sudah pindah penyedia
  const awal = !S.mulai; setel({ mulai: true }); if (layarKini[0] === 'kunci') gambar(); pesan(t('Key installed. Testing...', 'Kunci terpasang. Menguji...'));
  if (await sambungUlang()) { pesan(t('Connected. You are ready to talk.', 'Tersambung. Siap mengobrol.')); if (layarKini[0] === 'kunci') awal ? buka('beranda') : mundur(); }
}
Object.assign(A, {
  cekBaru: (v, b) => { tombolCek = b; b.disabled = true; b.textContent = t('Checking...', 'Memeriksa...'); HP.cekBaru(true); },
  unduhBaru: () => { tutupLembar(); pesan(t('Downloading. Progress is in the notification bar.', 'Mengunduh. Lihat perkembangannya di bilah notifikasi.')); HP.unduhBaru(); },
  lewatiBaru: v => { BARU.lewati = v; tulis('baru', BARU); tutupLembar(); },
  github: () => HP.buka('https://github.com/periyad1/PY-Speak'), simpanQris: () => HP.simpanQris()
});
{
  const lama = window.PYE;
  window.PYE = (n, d) => {
    if (n === 'rilis') terimaRilis(d);
    else if (n === 'masuk') terimaMasuk(d);
    else if (n === 'tempel') { const k = $('#kunci'); if (!k) return; const x = String(d.teks || '').trim();
      // Kunci API tidak pernah berisi spasi; teks lain di papan klip jangan sampai terkirim.
      if (!/^[A-Za-z0-9_.\-]{20,200}$/.test(x)) return pesan(t('No API key on the clipboard. Copy the key first.', 'Tidak ada kunci API di papan klip. Salin kuncinya dulu.'));
      k.value = x; $('[data-a=cekKunci]').click(); }
    else if (n === 'unduhan') pesan(d.hasil === 'selesai' ? t('Download finished. Tap the APK to install.', 'Unduhan selesai. Ketuk APK untuk memasang.') : d.hasil === 'tandaTangan' ? t('The APK signature does not match this app, so the file was deleted.', 'Tanda tangan APK tidak cocok dengan aplikasi ini, jadi berkasnya dihapus.') : t('Download failed. Try again.', 'Unduhan gagal. Coba lagi.'));
    else if (n === 'qris') pesan(d.ok ? t('QRIS saved to your gallery.', 'QRIS tersimpan di galeri.') : t('Could not save it. Take a screenshot instead.', 'Gagal menyimpan. Ambil tangkapan layar saja.'));
    else lama(n, d);
  };
  window.sesudahGambar = () => { clearTimeout(demoWaktu); if (layarKini[0] === 'sambut') demo(0, 0); };
}
gambar();
if (!S.model && HP.keadaanKunci(S.penyedia) === 1) sambungUlang().then(ok => { if (ok && ['beranda', 'sambut'].includes(layarKini[0])) buka('beranda'); });
setTimeout(() => { if (S.mulai && Date.now() - BARU.cek > 12 * 36e5) HP.cekBaru(false); }, 3000);

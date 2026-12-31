// Jembatan Android tiruan untuk uji di Chromium. window.UJI mengatur perilakunya.
(() => {
  const K = 'kv:'; const U = window.UJI = { log: [], ucapan: [], jawab: null, dengar: [], suaraOk: true };
  const kirim = (n, d, ms) => setTimeout(() => window.PYE && PYE(n, d), ms || 5);
  window.HP = {
    versi: () => '0.3.0', bahasa: () => 'en', gelap: () => matchMedia('(prefers-color-scheme:dark)').matches,
    baca: k => localStorage.getItem(K + k) || '', simpan: (k, v) => { localStorage.setItem(K + k, v); return true; }, hapusSemua: () => localStorage.clear(),
    simpanKunci: (p, v) => { localStorage.setItem('kunci-' + p, v); return true; }, keadaanKunci: p => U.kunciTerkunci ? 2 : localStorage.getItem('kunci-' + p) ? 1 : 0, akhirKunci: p => (localStorage.getItem('kunci-' + p) || '').slice(-4), tempel: () => kirim('tempel', { teks: U.klip || '' }, 5),
    minta(id, py, jalur, badan) {
      U.log.push({ py, jalur, badan: badan ? JSON.parse(badan) : null });
      let r = U.antre && U.antre.length ? U.antre.shift() : null;
      if (!r && py === 'openrouter') r = jalur === 'models' ? { status: 200, isi: { data: [['openai/gpt-9', ['text']], ['liquid/lfm-3-1.7b:free', ['text']], ['nvidia/nemotron-3-ultra:free', ['text']], ['google/gemma-4-31b-it:free', ['text']], ['x/gambar:free', ['image']], ['z-ai/glm-5.3:free', ['text']]].map(m => ({ id: m[0], architecture: { output_modalities: m[1] } })) } } : { status: 200, isi: { choices: [{ message: { content: JSON.stringify(buat({ systemInstruction: { parts: [{ text: JSON.parse(badan).messages[0].content }] } })) } }] } };
      if (!r) r = jalur.startsWith('models?') ? { status: 200, isi: { models: ['gemini-3.8-flash', 'gemini-3.5-flash-lite', 'gemini-3.1-flash-lite', 'gemini-3.1-pro-preview', 'gemini-3.5-flash-image', 'gemini-embedding-001'].map(n => ({ name: 'models/' + n, supportedGenerationMethods: ['generateContent'] })) } } : gem(buat(JSON.parse(badan)));
      kirim('jawab', { id, status: r.status, isi: typeof r.isi === 'string' ? r.isi : JSON.stringify(r.isi) }, U.lambat || 20);
    },
    dengar(b, k) { U.petunjuk = k; U.kali = (U.kali || 0) + 1; const n = U.dengar.shift(); if (!n) return; kirim('siap', {}, 5); if (n.suara) kirim('mulai', {}, 8); (n.sebagian || []).forEach((x, i) => kirim('sebagian', { teks: [x] }, 10 + i * 10)); if (n.hasil) kirim('hasil', { teks: n.hasil }, 60); if (n.galat) kirim('galat', { kode: n.galat }, 60); },
    cukup() { U.cukup = 1; }, batalDengar() {}, hening() {},
    ucap(x, b, s, l, id) { U.ucapan.push(x); kirim('ucapMulai', { id }, 5); kirim('ucapSelesai', { id }, 40); },
    suara: () => JSON.stringify([{ nama: 'a', bahasa: 'en-US', mutu: 400, daring: false }]), buka: u => U.log.push({ buka: u }), setelanSuara() {}, izinMik() {}, bilah() {}, cekBaru(m) { U.cekBaru = (U.cekBaru || 0) + 1; kirim('rilis', Object.assign({ manual: m }, U.rilis || { status: 404 }), 30); }, unduhBaru() { U.unduh = 1; kirim('unduhan', { hasil: 'selesai' }, 30); }, masuk(k) { U.masuk = (U.masuk || []).concat(k); }, batalMasuk() { U.batalMasuk = 1; }, tukarKode(k) { U.kode = k; }, simpanQris() { kirim('qris', { ok: true }, 10); }
  };
  const gem = o => ({ status: 200, isi: { candidates: [{ content: { parts: [{ text: '{"x":', thought: true }, { text: '```json\n' + JSON.stringify(o) + '\n```' }] } }] } });
  U.gem = gem;
  function buat(b) {
    const s = b.systemInstruction.parts[0].text;
    if (s.includes('"ok":true')) return { ok: true };
    if (s.includes('choose the ONE')) return { title: 'Present perfect with "for"', rule: 'Pakai have/has + verb 3 untuk hal yang mulai dulu dan masih berlanjut. Pakai "for" untuk lamanya.', examples: [{ wrong: 'I am teaching since ten years', right: 'I have been teaching for ten years' }], question: 'I ___ here for five years.', options: ['am working', 'have worked', 'work'], answer: 1, say: 'I have worked here for five years.', praise: 'Jawabanmu runtut dan memakai contoh nyata.' };
    if (s.includes('Explain an English word')) return { base: 'students', type: 'noun', meaning_id: 'mahasiswa', meaning_en: 'people who study', example: 'The students ask good questions.' };
    if (s.includes('what they want to say')) return { english: 'I got stuck in traffic.', note: 'Lebih alami daripada "trapped".' };
    if (s.includes('Write a short reading')) return { title: 'Coffee at work', text: 'One.\n\nTwo.' };
    return { reply: 'Ten years is a long time! What do your students find most difficult in your classes?', reply_id: 'Sepuluh tahun itu lama! Apa yang paling sulit bagi mahasiswamu?', suggestion: 'They often struggle with programming because it needs a lot of practice.', natural: 'I have been teaching at a university for ten years.',
      corrections: [{ wrong: 'am teaching', right: 'have been teaching', kind: 'present perfect', why: 'Kegiatan ini mulai dulu dan masih berlanjut.' }, { wrong: 'since', right: 'for', kind: 'for / since', why: 'Pakai "for" untuk lamanya waktu.' }, { wrong: 'bananas are', right: 'bananas is', kind: 'karangan', why: 'x' }], tip: 'Sebutkan alasannya dulu.' };
  }
})();

import http.server,threading,functools,os,json
from playwright.sync_api import sync_playwright
D=os.path.dirname(os.path.abspath(__file__));os.makedirs(D+'/gbr',exist_ok=True)
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(s,*a):pass
srv=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(H,directory=D+'/../assets'));threading.Thread(target=srv.serve_forever,daemon=True).start()
ok=[];
def cek(n,b): ok.append(bool(b)); print('OK  ' if b else 'GAGAL',n)
with sync_playwright() as p:
    b=p.chromium.launch(); c=b.new_context(viewport={'width':384,'height':780},device_scale_factor=2); g=c.new_page()
    err=[]; g.on('pageerror',lambda x:err.append(str(x))); g.on('console',lambda m:err.append(m.text) if m.type=='error' and 'favicon' not in m.text else None)
    g.add_init_script(path=D+'/tiruan.js'); g.goto(f'http://127.0.0.1:{srv.server_port}/index.html')
    a=lambda s:g.locator(s).first
    klik=lambda n,v=None:a(f'[data-a="{n}"]'+(f'[data-v="{v}"]' if v is not None else '')).click()
    foto=lambda n:(g.wait_for_timeout(120),g.screenshot(path=f'{D}/gbr/{n}.png'))
    foto('01-sambut'); cek('contoh koreksi tampil',g.inner_text('#demo')=='I am teaching since ten years.'); g.wait_for_timeout(3100); foto('01b-sambut'); cek('contoh berubah jadi benar',g.inner_text('#demo')=='I have been teaching for ten years.')
    g.evaluate("document.querySelector('#layar').scrollTop=9999"); foto('01c-sambut'); klik('ke','cobaDulu'); foto('01d-coba'); g.evaluate("UJI.dengar=[{hasil:['nice to meet you I want to speak English with confidence']}]"); klik('rekam'); g.wait_for_selector('.skor'); cek('coba tanpa kunci','Clearly' in g.inner_text('.skor') and g.evaluate('UJI.log.length')==0)
    klik('ke','siapkan'); foto('01e-siapkan'); cek('kembali sebelum selesai ke sambutan',g.evaluate("PYBack()&&PYBack()&&layarKini[0]")=='sambut'); klik('ke','siapkan'); klik('ke','kunci'); foto('02-kunci')
    cek('pengguna baru ditawari cara otomatis',g.locator('[data-a=masuk]').count()==1 and g.locator('#kunci').count()==0); klik('atur','gemini')
    a('#kunci').fill('AIzaTEST'); klik('cekKunci'); g.wait_for_selector('.muka')
    s=g.evaluate('S'); cek('model otomatis flash-lite terbaru, pro/gambar disaring',s['model']=='gemini-3.5-flash-lite' and s['daftar']==['gemini-3.5-flash-lite','gemini-3.1-flash-lite','gemini-3.8-flash'])
    g.wait_for_timeout(4300); foto('03-beranda')
    klik('ke','topik'); foto('04-topik'); klik('topik','6'); g.wait_for_selector('.guru .kata'); cek('Kuti bicara saat mulai',len(g.evaluate('UJI.ucapan'))==1)
    # dua potong ucapan dengan jeda, lalu selesai
    g.evaluate("UJI.dengar=[{sebagian:['I am','I am teaching at <b>university'],hasil:['I am teaching at university']},{sebagian:['since ten years'] }]")
    klik('mik'); g.wait_for_timeout(200); foto('05-dengar'); cek('ucapan disambung setelah jeda',g.inner_text('#langsung')=='I am teaching at university since ten years')
    klik('mik'); g.evaluate("PYE('hasil',{teks:['since ten years']})"); g.wait_for_selector('.saya .cek')
    m=g.evaluate('P.pesan[1]'); cek('teks lengkap terkirim',m['t']=='I am teaching at university since ten years'); cek('koreksi karangan dibuang',len(m['koreksi'])==2); cek('dua garis bawah',g.locator('.saya u').count()==2)
    foto('06-obrol'); klik('lihatKor'); foto('07-koreksi'); klik('tutup')
    h=g.evaluate('UJI.log[UJI.log.length-1].badan'); cek('riwayat mulai dari user dan berakhir user',h['contents'][0]['role']=='user' and h['contents'][-1]['role']=='user' and h['contents'][1]['role']=='model')
    cek('kunci tidak ikut isi permintaan','AIza' not in json.dumps(g.evaluate('UJI.log')))
    klik('arti'); cek('terjemahan',g.locator('.arti').count()==1)
    g.locator('.kata span',has_text='students').last.click(); g.wait_for_selector('[data-a=simpanKata]'); foto('08-kata'); klik('simpanKata')
    klik('bantu'); a('#bilang').fill('aku kena macet'); klik('bilang'); g.wait_for_selector('.alami'); foto('09-bantu'); klik('tutup')
    # HTML dari pengguna aman
    klik('ketik'); a('#ketikan').fill('<img src=x onerror=alert(1)> i am teaching'); klik('kirimKetik'); g.wait_for_timeout(200); cek('HTML pengguna tidak dijalankan',g.locator('#alur img').count()==0)
    # galat: 400 thinking -> ulang tanpa; 429 -> model cadangan
    g.evaluate("UJI.log=[];UJI.antre=[{status:400,isi:{error:{message:'thinking level unsupported'}}},{status:429,isi:{error:{message:'quota'}}}]"); klik('ketik'); a('#ketikan').fill('fine'); klik('kirimKetik'); g.wait_for_timeout(300)
    l=g.evaluate('UJI.log'); cek('ulang tanpa thinking lalu model cadangan',len(l)==3 and 'thinkingConfig' not in l[1]['badan']['generationConfig'] and '3.1-flash-lite' in l[2]['jalur'] and g.evaluate('P.n')==3)
    g.evaluate("UJI.antre=[{status:0,isi:'UnknownHostException'}]"); klik('ketik'); a('#ketikan').fill('no net'); klik('kirimKetik'); g.wait_for_selector('.galat'); foto('10-galat'); klik('cobaLagi'); g.wait_for_timeout(200); cek('coba lagi tidak menggandakan pesan',g.evaluate('P.n')==4 and g.locator('.galat').count()==0)
    g.reload(); g.wait_for_selector('.lanjut'); klik('lanjutkan'); cek('pelajaran tersimpan setelah aplikasi mati',g.locator('.saya').count()==4)
    klik('menuObrol'); foto('11-menu'); klik('akhiri'); g.wait_for_selector('.inti'); foto('12-rangkum'); klik('jawabSoal','0'); cek('soal salah','Not yet' in g.inner_text('#hasilSoal')); klik('jawabSoal','1'); cek('soal benar','Correct' in g.inner_text('#hasilSoal')); klik('simpanInti')
    klik('latihUcap'); g.evaluate("UJI.dengar=[{hasil:['I have work here for five years','I have worked here for five years']}]"); klik('rekam'); g.wait_for_selector('.skor'); foto('13-ucap'); cek('tebakan kedua dikenali','second guess' in g.inner_text('.skor'))
    g.evaluate("UJI.dengar=[{hasil:['I have work here for five years']}]"); klik('rekam'); g.wait_for_timeout(150); cek('6 dari 7',g.inner_text('.skor').startswith('6 of 7')); klik('tutup')
    klik('tab','beranda'); klik('tab','latih'); foto('14-latih'); klik('ulas'); klik('balik'); foto('15-ulas'); klik('nilai','1'); cek('ulasan selesai','All done' in g.inner_text('#layar'))
    klik('mundur'); klik('tab','kemajuan'); foto('16-kemajuan'); klik('tab','setelan'); foto('17-setelan')
    # bebas tangan
    g.evaluate("setel({bebas:true});UJI.dengar=[{hasil:['I like it']},{galat:7},{galat:7}]"); klik('tab','beranda'); klik('ke','akademik'); foto('18-akademik'); a('#riset').fill('Fatigue detection study'); klik('akademik','0'); g.wait_for_timeout(3000); cek('bebas tangan: mendengar dan mengirim sendiri',g.evaluate('P.n==1&&P.pesan.length==3'))
    cek('catatan riset masuk prompt','Fatigue detection study' in g.evaluate('UJI.log[UJI.log.length-1].badan.systemInstruction.parts[0].text'))
    g.wait_for_timeout(300); cek('hening berhenti sendiri',g.evaluate('Telinga.aktif')==False)
    klik('menuObrol'); klik('buang')
    # hening total pada mode ketuk
    g.evaluate("setel({bebas:false});UJI.dengar=[]"); klik('bebas'); g.wait_for_selector('.guru .kata'); klik('mik'); g.evaluate("PYE('galat',{kode:9})"); foto('19-izin'); cek('izin mikrofon dijelaskan',g.locator('[data-a=izinMik]').count()==1); cek('tombol kembali menutup lembar',g.evaluate('PYBack()') and g.locator('#lembar').is_hidden())
    g.evaluate('PYBack()'); klik('ke','bacaan'); klik('bacaan','0'); foto('20-baca'); klik('bahasBacaan'); g.wait_for_selector('.guru .kata'); g.evaluate('PYBack()')
    g.evaluate("setel({bhs:'id',tema:'gelap'});tema();buka('beranda')"); foto('21-gelap-id'); klik('lanjutkan'); klik('ketik'); a('#ketikan').fill('i am teaching since ten years'); klik('kirimKetik'); g.wait_for_selector('.saya .cek'); foto('22-gelap-obrol')
    # ---- 0.1.1: Save and test ----
    g.evaluate("setel({bhs:'en',tema:'terang'});tema();buka('kunci')")
    F="{status:403,isi:{error:{message:'The Gemini API free tier is not available for this project. To use the Gemini API, please set up billing'}}}"
    M="{status:200,isi:{models:[{name:'models/gemini-3.5-flash-lite',supportedGenerationMethods:['generateContent']}]}}"
    g.evaluate("setel({model:'',daftar:[]});UJI.antre=["+M+","+F+"]"); klik('cekKunci'); g.wait_for_timeout(300); cek('proyek tanpa paket gratis ditolak dengan pesan jelas','no free tier' in g.inner_text('#pesan') and g.evaluate("S.model")=='')
    klik('cekKunci'); g.wait_for_timeout(400); cek('kunci baik tersambung setelah balasan nyata',g.evaluate("S.model")=='gemini-3.5-flash-lite')
    g.evaluate("buka('kunci')"); klik('atur','groq'); cek('ganti penyedia mengosongkan model',g.evaluate("S.model")==''); klik('atur','gemini'); cek('kembali ke penyedia lama memulihkan model',g.evaluate("S.model")=='gemini-3.5-flash-lite')
    # ---- bunyi ----
    nk=lambda w,l,h:g.evaluate('([w,l,h])=>nilaiKata(w,l,h)',[w,l,h])
    cek('nilai kata',[nk('think','sink',['think']),nk('think','sink',['sync']),nk('think','sink',['fink','think']),nk('three','tree',['3']),nk('van','fan',['banana']),nk('worked','work',['work worked']),nk('right','ride',['write'])]==['tepat','tertukar','hampir','tepat','lain','hampir','tepat'])
    cek('frasa tidak mengacaukan nilai',g.evaluate("BUNYI.every(b=>b.p.every(([x,y])=>nilaiKata(x,y,[frasa(x)])=='tepat'&&nilaiKata(x,y,[frasa(y)])=='tertukar'))"))
    cek('pasangan sah',g.evaluate("BUNYI.length==10&&BUNYI.every(b=>b.p.every(([x,y])=>nilaiKata(x,y,[x])=='tepat'&&nilaiKata(x,y,[y])=='tertukar'&&nilaiKata(y,x,[y])=='tepat'))"))
    g.evaluate("buka('latih')"); klik('ke','bunyi'); foto('23-bunyi'); klik('bunyi','th1'); foto('24-bunyi1'); klik('latihBunyi')
    g.evaluate("UJI.dengar=[{suara:1,galat:7}]"); klik('rekamKata'); g.wait_for_timeout(40); cek('tanda bicara sekarang','Speak now' in g.inner_text('#rekamKata')); foto('31-rekam'); g.wait_for_timeout(100); cek('ada suara tapi tak dikenali','I heard your voice' in g.inner_text('#pesan') and g.evaluate('SB.nilai.length')==0)
    q=g.evaluate('[SB.soal[0].w,SB.soal[0].lawan]'); cek('petunjuk memuat kedua kata',g.evaluate('UJI.petunjuk')==f'The word is {q[0]}|The word is {q[1]}')
    g.evaluate("UJI.kali=0;UJI.dengar=[{galat:6},{galat:6},{galat:6}]"); klik('rekamKata'); g.wait_for_timeout(400); cek('hening dicoba 3 kali lalu dijelaskan',g.evaluate('UJI.kali')==3 and 'No sound came in' in g.inner_text('#pesan'))
    foto('32-frasa')
    for i in range(6):
        g.evaluate(f"UJI.dengar=[{{hasil:['the word is '+SB.soal[SB.i].{'lawan' if i==0 else 'w'}]}}]"); klik('rekamKata'); g.wait_for_selector('.skor')
        if i==0:
            foto('25-tertukar'); cek('pasangan yang tertukar disebut','sounded like' in g.inner_text('.skor'))
            g.evaluate("UJI.dengar=[{hasil:[SB.soal[SB.i].w]}]"); klik('rekamKata'); g.wait_for_timeout(150); cek('mengulang tidak menaikkan skor',g.evaluate('SB.nilai')==[0])
        klik('soalLanjut')
    cek('hasil 5 dari 6',g.inner_text('.skor')=='83%'); foto('26-hasil'); klik('mundur'); klik('latihTelinga'); w=g.evaluate('SB.soal[0].w'); cek('kata telinga diputar',g.evaluate('UJI.ucapan').pop()==w); klik('tebak',w); foto('27-telinga'); cek('telinga benar','Correct' in g.inner_text('.skor'))
    cek('tombol kembali bertingkat',g.evaluate("PYBack();layarKini[0]")=='bunyi1')
    # ---- skor ----
    k=lambda u:g.evaluate('u=>skor(u)',u)
    cek('rumus skor',k({'kata':100,'kor':4,'wpm':85,'dtk':60,'jeda':4})=={'g':80,'f':50} and k({'kata':20,'kor':0,'wpm':0,'dtk':0,'jeda':0})=={'g':None,'f':None})
    g.evaluate("buka('kemajuan')"); cek('skor kosong dijelaskan','at least 30 words' in g.inner_text('#grafik'))
    g.evaluate('''SKOR=[];[[49,55,38],[42,60,44],[35,62,null],[21,70,52],[14,68,58],[7,77,61],[0,82,66]].forEach(([h,a,f],i)=>{const d=new Date();d.setDate(d.getDate()-h);SKOR.push({id:i,tgl:hariIni(d),g:a,f:f,kata:120})});buka('kemajuan')'''); foto('28-grafik')
    g.locator('[data-a=titik][data-v="2"]').click(); cek('ketuk minggu menampilkan nilainya','62' in g.inner_text('.lgd') and '-' in g.inner_text('.lgd')); g.evaluate("setel({tema:'gelap',bhs:'id'});tema();gambar()"); foto('29-grafik-gelap')
    # peningkatan dari 0.1.0: riwayat lama diberi skor
    g.evaluate("localStorage.removeItem('kv:skor')"); g.reload(); cek('riwayat 0.1.0 ikut dihitung',g.evaluate('SKOR.length==RIWAYAT.length&&SKOR.length>0')); g.evaluate("buka('rangkum',RIWAYAT[0].id)"); foto('30-rangkum')
    # ---- 0.2.1: kunci cukup sekali ----
    g.evaluate("tutupLembar();setel({bhs:'en',tema:'terang'});tema();buka('kunci')"); foto('38-kunci-ada'); cek('kunci tersimpan tidak diminta lagi',g.locator('#kunci').count()==0 and 'TEST' in g.inner_text('#kunciAda')); klik('gantiKunci'); foto('39-kunci-baru')
    g.evaluate("UJI.klip='halo ini teks biasa'"); nl=g.evaluate('UJI.log.length'); klik('tempelKunci'); g.wait_for_timeout(100); cek('teks biasa di papan klip tidak dikirim','No API key' in g.inner_text('#pesan') and g.evaluate('UJI.log.length')==nl)
    g.evaluate("UJI.klip=' AIzaKunciBaru1234567890WXYZ\\n'"); klik('tempelKunci'); g.wait_for_timeout(400); cek('tempel dan sambungkan',g.evaluate("localStorage.getItem('kunci-gemini')")=='AIzaKunciBaru1234567890WXYZ' and g.locator('#kunci').count()==0)
    g.evaluate("setel({model:'',daftar:[]})"); g.reload(); g.wait_for_timeout(500); cek('setelan model hilang: tersambung sendiri',g.evaluate('S.model')=='gemini-3.5-flash-lite')
    g.evaluate("UJI.kunciTerkunci=1;buka('kunci')"); cek('kunci terkunci dijelaskan','locked' in g.inner_text('#kunciAda').lower()); g.evaluate("UJI.kunciTerkunci=0;P=null")
    # ---- 0.3.0: masuk otomatis ----
    g.evaluate("setel({bhs:'id'});buka('kunci')"); klik('atur','openrouter'); foto('40-masuk'); klik('masuk'); foto('41-tunggu'); cek('menunggu browser',g.evaluate('UJI.masuk.join()')=='false' and 'Menunggu' in g.inner_text('#layar'))
    g.evaluate("PYE('masuk',{ok:false,galat:'ditolak'})"); g.wait_for_timeout(50); cek('penolakan dijelaskan','tidak disetujui' in g.inner_text('#pesan') and g.locator('[data-a=masuk]').count()==1)
    klik('masuk'); klik('masukKode'); a('#kodeMasuk').fill('abc123'); foto('42-kode'); klik('kirimKode'); cek('jalur kode',g.evaluate("UJI.masuk.pop()===true&&UJI.kode")=='abc123')
    g.evaluate("localStorage.setItem('kunci-openrouter','sk-or-rahasiaABCD');UJI.log=[];PYE('masuk',{ok:true})"); g.wait_for_timeout(500); d=g.evaluate('S.daftar'); cek('hanya model gratis yang dipilih',d==['google/gemma-4-31b-it:free','z-ai/glm-5.3:free','openrouter/free','nvidia/nemotron-3-ultra:free'] and g.evaluate('S.model')==d[0])
    x=g.evaluate("UJI.log.pop()"); cek('uji balasan OpenRouter',x['jalur']=='chat/completions' and x['badan']['reasoning']=={'effort':'low'} and 'max_tokens' in x['badan'])
    g.evaluate("UJI.antre=[{status:200,isi:{error:{code:429,message:'Rate limit exceeded'}}}]"); cek('galat dalam status 200 ditangani',g.evaluate("AI.bilang(S,'halo').then(o=>o.en)")=='I got stuck in traffic.')
    g.evaluate("UJI.antre=[1,2,3].map(()=>({status:404,isi:{error:{code:404,message:'No endpoints found matching your data policy'}}}))"); cek('setelan privasi dijelaskan',g.evaluate("AI.bilang(S,'halo').catch(x=>x.kode)")=='kebijakan')
    g.evaluate("buka('kunci')"); klik('atur','gemini'); g.evaluate("setel({bhs:'en'})")
    # ---- 0.2.0: pembaruan dan QRIS ----
    g.evaluate("setel({bhs:'en',tema:'terang'});tema();tutupLembar();buka('tentang')"); g.wait_for_timeout(100); foto('33-tentang'); g.evaluate("document.querySelector('.qris').scrollIntoView({block:'center'})"); foto('34-qris'); cek('gambar QRIS termuat',g.evaluate("document.querySelector('.qris').naturalWidth")==960)
    klik('cekBaru'); g.wait_for_timeout(100); cek('belum ada rilis','No release' in g.inner_text('#pesan')); cek('tombol cek pulih',g.locator('[data-a=cekBaru]').is_enabled())
    R="{status:200,versi:'0.10.0',catatan:'<b>Baru</b> **tebal**\\n\\n**Pasang:** x'}"
    g.evaluate('UJI.rilis='+R); klik('cekBaru'); g.wait_for_selector('[data-a=unduhBaru]'); foto('35-baru'); x=g.inner_text('#lembar'); cek('catatan rilis aman dan ringkas','<b>Baru</b> tebal' in x and 'Pasang' not in x); klik('unduhBaru'); g.wait_for_timeout(100); cek('unduhan',g.evaluate('UJI.unduh')==1)
    cek('urutan versi',g.evaluate("[lebihBaru('0.10.0','0.9.9'),lebihBaru('0.2.0','0.2.0'),lebihBaru('0.2.1','0.2.0-dev.3'),lebihBaru('0.1.9','0.2.0')].join()")=='true,false,true,false')
    g.evaluate("buka('topik');HP.cekBaru(false)"); g.wait_for_timeout(100); cek('otomatis tidak menyela layar lain',g.locator('#lembar').is_hidden())
    g.evaluate("buka('beranda');HP.cekBaru(false)"); g.wait_for_selector('[data-a=lewatiBaru]'); klik('lewatiBaru'); g.evaluate("HP.cekBaru(false)"); g.wait_for_timeout(100); cek('versi dilewati tidak ditawarkan lagi',g.locator('#lembar').is_hidden())
    g.evaluate("BARU.cek=0;tulis('baru',BARU)"); g.reload(); g.wait_for_timeout(3300); a1=g.evaluate('UJI.cekBaru'); g.evaluate("BARU.cek=Date.now();tulis('baru',BARU)"); g.reload(); g.wait_for_timeout(3300); cek('cek otomatis tiap 12 jam',a1==1 and not g.evaluate('UJI.cekBaru'))
    foto('36-beranda'); g.evaluate("setel({tema:'gelap',bhs:'id'});tema();gambar()"); g.evaluate("document.querySelector('#layar').scrollTop=9999"); foto('37-beranda-gelap')
    lebar=0
    for w in (320,384):
        g.set_viewport_size({'width':w,'height':640})
        for n in ['beranda','topik','peran','akademik','bacaan','latih','bunyi','kemajuan','setelan','kunci','obrol','sambut','cobaDulu','siapkan','tentang']:
            g.evaluate(f"if('{n}'=='obrol'&&!P)P=RIWAYAT[0];buka('{n}')"); o=g.evaluate("[...document.querySelectorAll('main *')].filter(x=>!x.closest('svg')&&x.getBoundingClientRect().right>innerWidth+1).length")
            if o: lebar+=1; print('meluber',w,n,o)
    cek('tidak ada yang meluber',lebar==0); cek('tanpa galat JavaScript',not err); print(err)
    print(sum(ok),'/',len(ok))

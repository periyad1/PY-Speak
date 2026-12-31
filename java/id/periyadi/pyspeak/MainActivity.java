package id.periyadi.pyspeak;

import android.Manifest;
import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.res.Configuration;
import android.graphics.Color;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.speech.RecognitionListener;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.speech.tts.TextToSpeech;
import android.speech.tts.UtteranceProgressListener;
import android.speech.tts.Voice;
import android.view.View;
import android.view.WindowInsets;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayInputStream;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Locale;
import java.util.Set;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Layar tunggal: WebView untuk tampilan, Java untuk mikrofon, suara, jaringan, dan penyimpanan. */
public class MainActivity extends Activity {
    static final String ASAL = "https://pyspeak.local/";
    static final int IZIN_MIK = 7;

    private WebView web;
    private FrameLayout akar;
    private final Handler utama = new Handler(Looper.getMainLooper());
    private final ExecutorService kerja = Executors.newFixedThreadPool(3);
    private Simpanan simpanan;

    private SpeechRecognizer pendengar;
    private String bahasaTunda;
    /** Kata yang mungkin diucapkan (kedua kata dalam pasangan, jadi tidak memihak). Kosong untuk percakapan. */
    private ArrayList<String> petunjuk = new ArrayList<String>();
    private TextToSpeech tts;
    private Masuk masuk;
    private boolean ttsSiap;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        simpanan = new Simpanan(this);
        akar = new FrameLayout(this);
        web = new WebView(this);
        web.setBackgroundColor(Color.TRANSPARENT);
        akar.addView(web, new FrameLayout.LayoutParams(-1, -1));
        akar.setBackgroundColor(gelap() ? 0xFF1A1226 : 0xFFF5F3FA);
        setContentView(akar);

        // Target SDK 35 menggambar sampai tepi layar: sisakan ruang bilah sistem dan keyboard.
        akar.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() {
            @Override
            public WindowInsets onApplyWindowInsets(View v, WindowInsets i) {
                v.setPadding(i.getSystemWindowInsetLeft(), i.getSystemWindowInsetTop(),
                        i.getSystemWindowInsetRight(), i.getSystemWindowInsetBottom());
                return i.consumeSystemWindowInsets();
            }
        });

        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setTextZoom(Math.round(100 * Math.min(1.3f, getResources().getConfiguration().fontScale)));
        web.addJavascriptInterface(new Jembatan(), "HP");
        web.setWebViewClient(new WebViewClient() {
            @Override
            public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
                String u = r.getUrl().toString();
                if (u.startsWith(ASAL)) return aset(r.getUrl().getPath());
                return new WebResourceResponse("text/plain", "utf-8", new ByteArrayInputStream(new byte[0]));
            }

            @Override
            public boolean shouldOverrideUrlLoading(WebView v, String u) {
                return !u.startsWith(ASAL);
            }
        });
        web.loadUrl(ASAL + "index.html");
        siapkanSuara();
    }

    private boolean gelap() {
        return (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK)
                == Configuration.UI_MODE_NIGHT_YES;
    }

    private WebResourceResponse aset(String jalur) {
        try {
            String p = jalur == null ? "index.html" : jalur.substring(1);
            if (p.contains("..")) throw new java.io.IOException("jalur");
            String t = p.endsWith(".html") ? "text/html" : p.endsWith(".js") ? "application/javascript"
                    : p.endsWith(".css") ? "text/css" : p.endsWith(".woff2") ? "font/woff2"
                    : p.endsWith(".svg") ? "image/svg+xml" : p.endsWith(".png") ? "image/png" : "application/octet-stream";
            return new WebResourceResponse(t, "utf-8", getAssets().open(p));
        } catch (java.io.IOException e) {
            WebResourceResponse r = new WebResourceResponse("text/plain", "utf-8",
                    new ByteArrayInputStream(new byte[0]));
            r.setStatusCodeAndReasonPhrase(404, "Not Found");
            return r;
        }
    }

    void kirim(final String nama, final JSONObject isi) {
        utama.post(new Runnable() {
            @Override
            public void run() {
                if (web != null) {
                    web.evaluateJavascript("window.PYE&&PYE(" + JSONObject.quote(nama) + "," + isi + ")", null);
                }
            }
        });
    }

    static JSONObject obj(Object... kv) {
        JSONObject o = new JSONObject();
        try {
            for (int i = 0; i + 1 < kv.length; i += 2) o.put((String) kv[i], kv[i + 1]);
        } catch (org.json.JSONException e) {
            // kunci selalu teks tetap, tidak akan terjadi
        }
        return o;
    }

    // ---------- Mendengar ----------
    private void dengar(String bahasa) {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            bahasaTunda = bahasa;
            requestPermissions(new String[]{Manifest.permission.RECORD_AUDIO}, IZIN_MIK);
            return;
        }
        if (!SpeechRecognizer.isRecognitionAvailable(this)) {
            kirim("galat", obj("kode", 100));
            return;
        }
        if (tts != null) tts.stop();
        if (pendengar == null) {
            pendengar = SpeechRecognizer.createSpeechRecognizer(this);
            pendengar.setRecognitionListener(new Telinga());
        }
        Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
        i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
        i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, bahasa);
        i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, bahasa);
        i.putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true);
        i.putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5);
        i.putExtra(RecognizerIntent.EXTRA_CALLING_PACKAGE, getPackageName());
        i.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_COMPLETE_SILENCE_LENGTH_MILLIS, 2500L);
        i.putExtra(RecognizerIntent.EXTRA_SPEECH_INPUT_POSSIBLY_COMPLETE_SILENCE_LENGTH_MILLIS, 2500L);
        // Nilai EXTRA_BIASING_STRINGS (API 33); versi lama mengabaikannya.
        if (!petunjuk.isEmpty()) i.putStringArrayListExtra("android.speech.extra.BIASING_STRINGS", petunjuk);
        try {
            pendengar.startListening(i);
            getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        } catch (RuntimeException e) {
            buangPendengar();
            kirim("galat", obj("kode", 5));
        }
    }

    private void buangPendengar() {
        if (pendengar != null) {
            pendengar.destroy();
            pendengar = null;
        }
    }

    @Override
    public void onRequestPermissionsResult(int kode, String[] izin, int[] hasil) {
        if (kode != IZIN_MIK) return;
        String b = bahasaTunda;
        bahasaTunda = null;
        if (hasil.length > 0 && hasil[0] == PackageManager.PERMISSION_GRANTED && b != null) dengar(b);
        else kirim("galat", obj("kode", 9));
    }

    private class Telinga implements RecognitionListener {
        private long rmsAkhir;

        @Override public void onReadyForSpeech(Bundle b) { kirim("siap", obj()); }
        @Override public void onBeginningOfSpeech() { kirim("mulai", obj()); }
        @Override public void onBufferReceived(byte[] d) { }
        @Override public void onEndOfSpeech() { kirim("diam", obj()); }
        @Override public void onEvent(int t, Bundle b) { }

        @Override
        public void onRmsChanged(float db) {
            long now = System.currentTimeMillis();
            if (now - rmsAkhir < 80 || Float.isNaN(db) || Float.isInfinite(db)) return;
            rmsAkhir = now;
            kirim("rms", obj("db", (double) db));
        }

        @Override
        public void onError(int e) {
            if (e == SpeechRecognizer.ERROR_RECOGNIZER_BUSY || e == SpeechRecognizer.ERROR_CLIENT || e == 11) {
                buangPendengar();
            }
            kirim("galat", obj("kode", e));
        }

        @Override public void onPartialResults(Bundle b) { teruskan("sebagian", b); }
        @Override public void onResults(Bundle b) { teruskan("hasil", b); }

        private void teruskan(String nama, Bundle b) {
            JSONArray a = new JSONArray();
            ArrayList<String> l = b == null ? null : b.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
            if (l != null) for (String x : l) if (x != null) a.put(x);
            kirim(nama, obj("teks", a));
        }
    }

    // ---------- Bicara ----------
    private void siapkanSuara() {
        tts = new TextToSpeech(this, new TextToSpeech.OnInitListener() {
            @Override
            public void onInit(int st) {
                ttsSiap = st == TextToSpeech.SUCCESS;
                kirim("suara", obj("ada", ttsSiap));
            }
        });
        tts.setOnUtteranceProgressListener(new UtteranceProgressListener() {
            @Override public void onStart(String id) { kirim("ucapMulai", obj("id", id)); }
            @Override public void onDone(String id) { kirim("ucapSelesai", obj("id", id)); }
            @Override public void onError(String id) { kirim("ucapSelesai", obj("id", id, "gagal", true)); }
        });
    }

    private void ucap(String teks, String bahasa, String suara, float laju, String id) {
        if (tts == null || !ttsSiap) {
            kirim("ucapSelesai", obj("id", id, "gagal", true));
            return;
        }
        int r = tts.setLanguage(Locale.forLanguageTag(bahasa));
        if (r == TextToSpeech.LANG_MISSING_DATA || r == TextToSpeech.LANG_NOT_SUPPORTED) {
            kirim("ucapSelesai", obj("id", id, "gagal", true, "tanpaBahasa", true));
            return;
        }
        if (suara != null && suara.length() > 0) {
            for (Voice v : daftarSuara()) if (suara.equals(v.getName())) tts.setVoice(v);
        }
        tts.setSpeechRate(laju);
        int maks = TextToSpeech.getMaxSpeechInputLength() - 10;
        if (teks.length() > maks) teks = teks.substring(0, maks);
        if (tts.speak(teks, TextToSpeech.QUEUE_FLUSH, null, id) != TextToSpeech.SUCCESS) {
            kirim("ucapSelesai", obj("id", id, "gagal", true));
        }
    }

    private ArrayList<Voice> daftarSuara() {
        ArrayList<Voice> l = new ArrayList<Voice>();
        try {
            Set<Voice> s = tts.getVoices();
            if (s != null) {
                for (Voice v : s) {
                    if (v != null && v.getLocale() != null && v.getLocale().getLanguage().startsWith("en")
                            && !v.getFeatures().contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED)) l.add(v);
                }
            }
        } catch (RuntimeException e) {
            // sebagian mesin suara gagal memberi daftar; pakai suara bawaan
        }
        return l;
    }

    // ---------- Jembatan ke halaman ----------
    private class Jembatan {
        @JavascriptInterface public String versi() { return BuildInfo.VERSI; }
        @JavascriptInterface public String bahasa() { return Locale.getDefault().getLanguage(); }
        @JavascriptInterface public boolean gelap() { return MainActivity.this.gelap(); }

        @JavascriptInterface public String baca(String k) { return simpanan.baca(k); }
        @JavascriptInterface public boolean simpan(String k, String v) { return simpanan.tulis(k, v); }
        @JavascriptInterface public void hapusSemua() { simpanan.hapusSemua(); }

        @JavascriptInterface public boolean simpanKunci(String p, String v) { return simpanan.tulisKunci(p, v); }
        @JavascriptInterface public int keadaanKunci(String p) { return simpanan.keadaanKunci(p); }
        @JavascriptInterface public String akhirKunci(String p) {
            String k = simpanan.bacaKunci(p);
            return k.length() > 12 ? k.substring(k.length() - 4) : "";
        }

        /** Isi papan klip, hanya saat pengguna mengetuk tombol Tempel. */
        @JavascriptInterface
        public void tempel() {
            utama.post(new Runnable() { @Override public void run() {
                String x = "";
                try {
                    android.content.ClipboardManager c = (android.content.ClipboardManager) getSystemService(CLIPBOARD_SERVICE);
                    if (c.hasPrimaryClip()) x = String.valueOf(c.getPrimaryClip().getItemAt(0).coerceToText(MainActivity.this));
                } catch (RuntimeException e) {
                    // papan klip tidak bisa dibaca; pengguna masih bisa menempel sendiri
                }
                kirim("tempel", obj("teks", x));
            } });
        }

        @JavascriptInterface
        public void minta(final String id, final String penyedia, final String jalur, final String badan) {
            kerja.execute(new Runnable() {
                @Override
                public void run() {
                    kirim("jawab", Jaringan.minta(id, penyedia, jalur, badan, simpanan.bacaKunci(penyedia), simpanan.keadaanKunci(penyedia)));
                }
            });
        }

        @JavascriptInterface
        public void dengar(final String bahasa, final String kata) {
            utama.post(new Runnable() { @Override public void run() {
                petunjuk = new ArrayList<String>();
                if (kata != null) for (String k : kata.split("\\|")) if (k.length() > 0) petunjuk.add(k);
                MainActivity.this.dengar(bahasa);
            } });
        }

        @JavascriptInterface
        public void cukup() {
            utama.post(new Runnable() { @Override public void run() {
                if (pendengar != null) pendengar.stopListening();
                getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            } });
        }

        @JavascriptInterface
        public void batalDengar() {
            utama.post(new Runnable() { @Override public void run() {
                if (pendengar != null) pendengar.cancel();
                getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            } });
        }

        @JavascriptInterface
        public void ucap(final String t, final String b, final String s, final float l, final String id) {
            utama.post(new Runnable() { @Override public void run() { MainActivity.this.ucap(t, b, s, l, id); } });
        }

        @JavascriptInterface
        public void hening() {
            utama.post(new Runnable() { @Override public void run() { if (tts != null) tts.stop(); } });
        }

        @JavascriptInterface
        public String suara() {
            JSONArray a = new JSONArray();
            if (ttsSiap) for (Voice v : daftarSuara()) {
                a.put(obj("nama", v.getName(), "bahasa", v.getLocale().toLanguageTag(),
                        "mutu", v.getQuality(), "daring", v.isNetworkConnectionRequired()));
            }
            return a.toString();
        }

        @JavascriptInterface
        public void buka(final String u) {
            if (u == null || !u.startsWith("https://")) return;
            utama.post(new Runnable() { @Override public void run() {
                try { startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(u))); }
                catch (RuntimeException e) { kirim("tanpaBrowser", obj()); }
            } });
        }

        /** Masuk ke OpenRouter lewat browser. kode = true: tanpa kembali otomatis, pengguna menyalin kode. */
        @JavascriptInterface
        public void masuk(final boolean kode) {
            utama.post(new Runnable() { @Override public void run() {
                if (masuk != null) masuk.batalkan();
                masuk = new Masuk(null, Masuk.TUKAR);
                // Disimpan supaya kode tetap bisa ditukar bila Android menutup aplikasi selagi browser terbuka.
                simpanan.tulis("masuk", masuk.rahasia);
                try {
                    String u = kode ? masuk.alamatKode() : masuk.mulai(penerima());
                    startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(u)));
                } catch (Exception e) {
                    masuk.batalkan();
                    kirim("masuk", obj("ok", false, "galat", "browser"));
                }
            } });
        }

        @JavascriptInterface
        public void tukarKode(final String kode) {
            kerja.execute(new Runnable() { @Override public void run() {
                String r = simpanan.baca("masuk");
                if (r.length() == 0) kirim("masuk", obj("ok", false, "galat", "kode"));
                else new Masuk(r, Masuk.TUKAR).tukarKode(kode, penerima());
            } });
        }

        @JavascriptInterface
        public void batalMasuk() {
            utama.post(new Runnable() { @Override public void run() { if (masuk != null) masuk.batalkan(); } });
        }

        @JavascriptInterface
        public void cekBaru(final boolean manual) {
            kerja.execute(new Runnable() { @Override public void run() { kirim("rilis", Pembaruan.cek(manual)); } });
        }

        @JavascriptInterface
        public void unduhBaru() {
            new Thread(new Runnable() { @Override public void run() {
                String h = Pembaruan.unduh(getApplicationContext());
                kirim("unduhan", obj("hasil", h));
                if ("selesai".equals(h)) utama.post(new Runnable() { @Override public void run() {
                    Pembaruan.bukaUnduhan(getApplicationContext());
                } });
            } }, "pyspeak-unduh").start();
        }

        /** Menyimpan QRIS ke galeri. Android 10+ tidak memerlukan izin untuk ini. */
        @JavascriptInterface
        public void simpanQris() {
            kerja.execute(new Runnable() { @Override public void run() { kirim("qris", obj("ok", tulisQris())); } });
        }

        @JavascriptInterface
        public void setelanSuara() {
            utama.post(new Runnable() { @Override public void run() {
                try { startActivity(new Intent("com.android.settings.TTS_SETTINGS")); }
                catch (RuntimeException e) {
                    try { startActivity(new Intent(android.provider.Settings.ACTION_SETTINGS)); }
                    catch (RuntimeException e2) { /* tidak ada layar setelan */ }
                }
            } });
        }

        @JavascriptInterface
        public void izinMik() {
            utama.post(new Runnable() { @Override public void run() {
                startActivity(new Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.parse("package:" + getPackageName())));
            } });
        }

        @JavascriptInterface
        public void bilah(final boolean gelap) {
            utama.post(new Runnable() { @Override public void run() {
                akar.setBackgroundColor(gelap ? 0xFF1A1226 : 0xFFF5F3FA);
                // 0x2000 = ikon status gelap, 0x10 = ikon navigasi gelap (API 26)
                getWindow().getDecorView().setSystemUiVisibility(gelap ? 0 : 0x2000 | 0x10);
            } });
        }
    }

    private Masuk.Hasil penerima() {
        return new Masuk.Hasil() {
            @Override public void selesai(String kunci, String galat) {
                boolean ok = kunci != null && simpanan.tulisKunci("openrouter", kunci);
                if (ok) simpanan.hapus("masuk");
                kirim("masuk", obj("ok", ok, "galat", ok ? "" : galat == null ? "simpan" : galat));
            }
        };
    }

    private boolean tulisQris() {
        if (android.os.Build.VERSION.SDK_INT < 29) return false;
        Uri u = null;
        try {
            android.content.ContentValues v = new android.content.ContentValues();
            v.put("_display_name", "QRIS-PY-Speak.png");
            v.put("mime_type", "image/png");
            v.put("relative_path", "Pictures/PY-Speak");
            u = getContentResolver().insert(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, v);
            if (u == null) return false;
            java.io.InputStream in = getAssets().open("qris.png");
            java.io.OutputStream o = getContentResolver().openOutputStream(u);
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
            o.close();
            in.close();
            return true;
        } catch (Exception e) {
            if (u != null) getContentResolver().delete(u, null, null);
            return false;
        }
    }

    // ---------- Daur hidup ----------
    @Override
    public void onConfigurationChanged(Configuration c) {
        super.onConfigurationChanged(c);
        kirim("tema", obj("gelap", gelap()));
    }

    @Override
    protected void onPause() {
        super.onPause();
        // Dialog izin mikrofon juga memicu onPause; jangan batalkan yang sedang ditunggu.
        if (bahasaTunda == null) {
            if (pendengar != null) pendengar.cancel();
            if (tts != null) tts.stop();
            getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            kirim("jeda", obj());
        }
    }

    @Override
    public void onBackPressed() {
        web.evaluateJavascript("window.PYBack?PYBack():false", new ValueCallback<String>() {
            @Override public void onReceiveValue(String v) { if (!"true".equals(v)) moveTaskToBack(true); }
        });
    }

    @Override
    protected void onDestroy() {
        buangPendengar();
        if (masuk != null) masuk.batalkan();
        if (tts != null) tts.shutdown();
        kerja.shutdownNow();
        akar.removeAllViews();
        WebView w = web;
        web = null;
        w.destroy();
        super.onDestroy();
    }
}

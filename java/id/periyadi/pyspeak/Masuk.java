package id.periyadi.pyspeak;

import org.json.JSONObject;

import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.SocketTimeoutException;
import java.net.URL;
import java.net.URLDecoder;
import java.security.MessageDigest;
import java.security.SecureRandom;

/**
 * Masuk ke OpenRouter dengan OAuth PKCE. Pengguna masuk dan menyetujui sendiri di browser;
 * OpenRouter membuat kunci, aplikasi menerimanya lewat http://localhost di HP ini saja.
 * Kunci tidak pernah lewat halaman WebView.
 */
final class Masuk {
    interface Hasil { void selesai(String kunci, String galat); }

    static final String TUKAR = "https://openrouter.ai/api/v1/auth/keys";
    static final long BATAS_MS = 10L * 60 * 1000;
    private static final SecureRandom ACAK = new SecureRandom();

    private final String tukar;
    final String rahasia;
    final String state;
    private volatile ServerSocket server;
    private volatile boolean batal;

    Masuk(String rahasia, String tukar) {
        this.rahasia = rahasia == null ? acak(32) : rahasia;
        this.tukar = tukar;
        this.state = acak(16);
    }

    static String acak(int n) {
        byte[] b = new byte[n];
        ACAK.nextBytes(b);
        return b64(b);
    }

    /** Base64url tanpa padding (RFC 7636). */
    static String b64(byte[] d) {
        String a = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
        StringBuilder s = new StringBuilder();
        for (int i = 0; i < d.length; i += 3) {
            int v = (d[i] & 255) << 16 | (i + 1 < d.length ? (d[i + 1] & 255) << 8 : 0) | (i + 2 < d.length ? d[i + 2] & 255 : 0);
            s.append(a.charAt(v >> 18 & 63)).append(a.charAt(v >> 12 & 63));
            if (i + 1 < d.length) s.append(a.charAt(v >> 6 & 63));
            if (i + 2 < d.length) s.append(a.charAt(v & 63));
        }
        return s.toString();
    }

    static String tantangan(String rahasia) {
        try {
            return b64(MessageDigest.getInstance("SHA-256").digest(rahasia.getBytes("US-ASCII")));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    private String dasar() {
        return "https://openrouter.ai/auth?code_challenge=" + tantangan(rahasia)
                + "&code_challenge_method=S256&key_label=PY-Speak";
    }

    /** Alamat tanpa kembali otomatis: OpenRouter menampilkan kode untuk disalin. */
    String alamatKode() { return dasar(); }

    /** Membuka penerima di localhost dan mengembalikan alamat masuk. */
    String mulai(final Hasil h) throws IOException {
        server = new ServerSocket(0, 8, InetAddress.getByName("127.0.0.1"));
        server.setSoTimeout(2000);
        String u = dasar() + "&state=" + state + "&callback_url=http%3A%2F%2Flocalhost%3A" + server.getLocalPort() + "%2Fcallback";
        Thread t = new Thread(new Runnable() { @Override public void run() { layani(h); } }, "pyspeak-masuk");
        t.setDaemon(true);
        t.start();
        return u;
    }

    void batalkan() {
        batal = true;
        tutup();
    }

    private void tutup() {
        try {
            if (server != null) server.close();
        } catch (IOException e) {
            // sudah tertutup
        }
    }

    private void layani(Hasil h) {
        long akhir = System.currentTimeMillis() + BATAS_MS;
        try {
            while (!batal && System.currentTimeMillis() < akhir) {
                Socket s;
                try {
                    s = server.accept();
                } catch (SocketTimeoutException e) {
                    continue;
                }
                String[] r;
                try {
                    s.setSoTimeout(5000);
                    r = terima(s);
                } catch (IOException e) {
                    r = null; // sambungan yang tidak lengkap; tunggu yang berikutnya
                } finally {
                    s.close();
                }
                if (r == null) continue;
                tutup();
                if (r[0] == null) h.selesai(null, "ditolak");
                else tukarKode(r[0], h);
                return;
            }
            if (!batal) h.selesai(null, "habis");
        } catch (IOException e) {
            if (!batal) h.selesai(null, "jaringan");
        } finally {
            tutup();
        }
    }

    /** null = bukan panggilan yang sah; {null} = pengguna menolak; {kode} = berhasil. */
    private String[] terima(Socket s) throws IOException {
        BufferedReader b = new BufferedReader(new InputStreamReader(s.getInputStream(), "US-ASCII"), 2048);
        StringBuilder q = new StringBuilder();
        int c;
        while ((c = b.read()) >= 0 && c != '\n' && q.length() < 4096) q.append((char) c);
        String[] p = q.toString().trim().split(" ");
        String baris;
        int n = 0;
        while (n++ < 100 && (baris = b.readLine()) != null && baris.length() > 0) { /* lewati header */ }
        String[] hasil = null;
        if (p.length >= 2 && "GET".equals(p[0]) && (p[1].equals("/callback") || p[1].startsWith("/callback?"))) {
            String kode = ambil(p[1], "code");
            if (kode == null) hasil = new String[]{null}; // state tidak dikirim saat ditolak
            else if (MessageDigest.isEqual(state.getBytes("US-ASCII"), String.valueOf(ambil(p[1], "state")).getBytes("US-ASCII"))) hasil = new String[]{kode};
        }
        boolean ok = hasil != null && hasil[0] != null;
        String isi = "<!DOCTYPE html><html><head><meta charset=utf-8><meta name=viewport content='width=device-width,initial-scale=1'><title>PY-Speak</title>"
                + "<style>body{font:19px/1.5 sans-serif;background:#3A2463;color:#fff;text-align:center;padding:18vh 24px}a{display:inline-block;margin-top:20px;background:#FFB81F;color:#241539;padding:15px 30px;border-radius:14px;font-weight:700;text-decoration:none}</style></head><body><h1>"
                + (ok ? "Berhasil masuk" : "Belum tersambung") + "</h1><p>" + (ok ? "Kembali ke PY-Speak. Kuncinya dipasang otomatis." : "Kembali ke PY-Speak untuk mencoba lagi.")
                + "</p><a href='pyspeak://kembali'>Buka PY-Speak</a></body></html>";
        byte[] d = isi.getBytes("UTF-8");
        OutputStream o = s.getOutputStream();
        o.write(((hasil == null ? "HTTP/1.1 404 Not Found" : "HTTP/1.1 200 OK") + "\r\nContent-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\nReferrer-Policy: no-referrer\r\nContent-Length: " + d.length + "\r\nConnection: close\r\n\r\n").getBytes("US-ASCII"));
        o.write(d);
        o.flush();
        return hasil;
    }

    static String ambil(String jalur, String nama) throws IOException {
        int i = jalur.indexOf('?');
        if (i < 0) return null;
        for (String kv : jalur.substring(i + 1).split("&")) {
            if (kv.startsWith(nama + "=")) {
                try {
                    String v = URLDecoder.decode(kv.substring(nama.length() + 1), "UTF-8");
                    return v.length() == 0 ? null : v;
                } catch (IllegalArgumentException e) {
                    return null;
                }
            }
        }
        return null;
    }

    /** Menukar kode sekali pakai dengan kunci. Memblokir; panggil di thread kerja. */
    void tukarKode(String kode, Hasil h) {
        HttpURLConnection c = null;
        try {
            byte[] d = new JSONObject().put("code", kode).put("code_verifier", rahasia)
                    .put("code_challenge_method", "S256").toString().getBytes("UTF-8");
            c = (HttpURLConnection) new URL(tukar).openConnection();
            c.setInstanceFollowRedirects(false);
            c.setConnectTimeout(15000);
            c.setReadTimeout(30000);
            c.setRequestMethod("POST");
            c.setDoOutput(true);
            c.setRequestProperty("Content-Type", "application/json");
            OutputStream o = c.getOutputStream();
            o.write(d);
            o.close();
            int st = c.getResponseCode();
            if (st != 200) {
                h.selesai(null, st == 403 || st == 400 ? "kode" : "jaringan");
                return;
            }
            InputStream in = c.getInputStream();
            ByteArrayOutputStream b = new ByteArrayOutputStream();
            byte[] buf = new byte[4096];
            int n;
            while ((n = in.read(buf)) > 0 && b.size() < 65536) b.write(buf, 0, n);
            in.close();
            String k = new JSONObject(b.toString("UTF-8")).optString("key", "");
            h.selesai(k.length() > 0 ? k : null, k.length() > 0 ? null : "kode");
        } catch (Exception e) {
            h.selesai(null, "jaringan");
        } finally {
            if (c != null) c.disconnect();
        }
    }
}

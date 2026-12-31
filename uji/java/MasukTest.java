package id.periyadi.pyspeak;
import com.sun.net.httpserver.*;
import java.io.*; import java.net.*; import java.util.concurrent.*;
public class MasukTest {
    static int gagal; static void cek(String n, boolean b) { System.out.println((b ? "OK   " : "GAGAL ") + n); if (!b) gagal++; }
    static int get(String u) throws Exception { HttpURLConnection c = (HttpURLConnection) new URL(u).openConnection(); return c.getResponseCode(); }
    static String[] jalan(HttpServer s, String mode) throws Exception {
        final BlockingQueue<String[]> q = new LinkedBlockingQueue<>();
        Masuk m = new Masuk(null, "http://127.0.0.1:" + s.getAddress().getPort() + "/tukar");
        String u = m.mulai((k, g) -> q.add(new String[]{k, g}));
        String cb = URLDecoder.decode(u.substring(u.indexOf("callback_url=") + 13), "UTF-8");
        cek("alamat sah " + mode, u.startsWith("https://openrouter.ai/auth?") && u.contains("code_challenge=" + Masuk.tantangan(m.rahasia)) && cb.matches("http://localhost:\\d+/callback") && !u.contains(m.rahasia));
        cek("favicon diabaikan", get(cb.replace("/callback", "/favicon.ico")) == 404);
        if (mode.equals("ok")) { cek("state palsu ditolak", get(cb + "?code=curian&state=salah") == 404); cek("callback", get(cb + "?code=k%2B1&state=" + m.state) == 200); }
        if (mode.equals("salah")) get(cb + "?code=lain&state=" + m.state);
        if (mode.equals("tolak")) get(cb + "?error=access_denied");
        if (mode.equals("batal")) { m.batalkan(); return q.poll(3, TimeUnit.SECONDS); }
        return q.poll(8, TimeUnit.SECONDS);
    }
    public static void main(String[] a) throws Exception {
        cek("PKCE RFC 7636", Masuk.tantangan("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk").equals("E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"));
        cek("panjang rahasia", new Masuk(null, "").rahasia.length() == 43);
        HttpServer s = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0); final String[] isi = {""};
        s.createContext("/tukar", x -> { isi[0] = new String(x.getRequestBody().readAllBytes(), "UTF-8"); boolean ok = isi[0].contains("k+1") && isi[0].contains("S256"); byte[] d = (ok ? "{\"key\":\"sk-or-v1-uji\"}" : "{\"error\":{}}").getBytes(); x.sendResponseHeaders(ok ? 200 : 403, d.length); x.getResponseBody().write(d); x.close(); }); s.start();
        String[] r = jalan(s, "ok"); cek("kunci diterima", r != null && "sk-or-v1-uji".equals(r[0]) && isi[0].contains("code_verifier"));
        r = jalan(s, "salah"); cek("kode salah", r != null && r[0] == null && "kode".equals(r[1]));
        r = jalan(s, "tolak"); cek("ditolak", r != null && "ditolak".equals(r[1]));
        cek("batal tidak mengirim apa pun", jalan(s, "batal") == null);
        s.stop(0); System.out.println(gagal == 0 ? "Java: semua lolos" : "Java: " + gagal + " GAGAL"); System.exit(gagal);
    }
}

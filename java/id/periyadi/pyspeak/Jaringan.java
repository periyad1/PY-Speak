package id.periyadi.pyspeak;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/** Panggilan AI. Tiap kunci hanya pernah dikirim ke alamat penyedianya sendiri. */
final class Jaringan {
    private Jaringan() { }

    static JSONObject minta(String id, String penyedia, String jalur, String badan, String kunci, int keadaan) {
        HttpURLConnection c = null;
        try {
            String dasar;
            if ("gemini".equals(penyedia)) dasar = "https://generativelanguage.googleapis.com/v1beta/";
            else if ("groq".equals(penyedia)) dasar = "https://api.groq.com/openai/v1/";
            else if ("openrouter".equals(penyedia)) dasar = "https://openrouter.ai/api/v1/";
            else return MainActivity.obj("id", id, "status", -2, "isi", "");
            if (kunci.length() == 0) return MainActivity.obj("id", id, "status", keadaan == 2 ? -4 : -3, "isi", "");

            c = (HttpURLConnection) new URL(dasar + jalur).openConnection();
            c.setInstanceFollowRedirects(false);
            c.setConnectTimeout(15000);
            c.setReadTimeout(60000);
            if ("gemini".equals(penyedia)) c.setRequestProperty("x-goog-api-key", kunci);
            else c.setRequestProperty("Authorization", "Bearer " + kunci);
            if (badan != null && badan.length() > 0) {
                c.setRequestMethod("POST");
                c.setDoOutput(true);
                c.setRequestProperty("Content-Type", "application/json; charset=utf-8");
                OutputStream o = c.getOutputStream();
                o.write(badan.getBytes("UTF-8"));
                o.close();
            }
            int st = c.getResponseCode();
            InputStream in = st >= 400 ? c.getErrorStream() : c.getInputStream();
            ByteArrayOutputStream b = new ByteArrayOutputStream();
            if (in != null) {
                byte[] buf = new byte[8192];
                int n;
                while ((n = in.read(buf)) > 0) {
                    b.write(buf, 0, n);
                    if (b.size() > 4000000) break;
                }
                in.close();
            }
            return MainActivity.obj("id", id, "status", st, "isi", b.toString("UTF-8"));
        } catch (Exception e) {
            return MainActivity.obj("id", id, "status", 0, "isi", e.getClass().getSimpleName());
        } finally {
            if (c != null) c.disconnect();
        }
    }
}

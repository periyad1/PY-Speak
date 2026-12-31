package id.periyadi.pyspeak;

import android.app.DownloadManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.content.pm.Signature;
import android.database.Cursor;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.os.ParcelFileDescriptor;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Arrays;

/**
 * Pembaruan dari GitHub Releases, pola PY-Droid dan PY-Cast: unduh lewat DownloadManager,
 * cocokkan tanda tangan dengan aplikasi terpasang, lalu buka daftar Unduhan.
 * Sengaja TANPA izin REQUEST_INSTALL_PACKAGES (memicu blokir Play Protect).
 */
final class Pembaruan {
    static final String API = "https://api.github.com/repos/periyad1/PY-Speak/releases/latest";
    static final String UNDUH = "https://github.com/periyad1/PY-Speak/releases/download/";
    private static volatile String alamat = "";
    private static volatile String nama = "";
    private static volatile boolean berjalan;

    private Pembaruan() { }

    /** status: 200 = ada rilis, 404 = belum ada rilis, 0 = tidak tersambung. */
    static JSONObject cek(boolean manual) {
        HttpURLConnection h = null;
        try {
            h = (HttpURLConnection) new URL(API).openConnection();
            h.setConnectTimeout(8000);
            h.setReadTimeout(8000);
            h.setRequestProperty("Accept", "application/vnd.github+json");
            h.setRequestProperty("User-Agent", "PY-Speak");
            int st = h.getResponseCode();
            if (st != 200) return MainActivity.obj("status", st, "manual", manual);
            ByteArrayOutputStream b = new ByteArrayOutputStream();
            InputStream in = h.getInputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            in.close();
            JSONObject j = new JSONObject(b.toString("UTF-8"));
            String v = j.optString("tag_name", "").replaceFirst("^v", "");
            String apk = "PY-Speak-" + v + ".apk";
            String url = "";
            JSONArray a = j.optJSONArray("assets");
            for (int i = 0; a != null && i < a.length(); i++) {
                JSONObject o = a.getJSONObject(i);
                if (apk.equals(o.optString("name"))) url = o.optString("browser_download_url");
            }
            if (!v.matches("\\d+\\.\\d+\\.\\d+") || !url.startsWith(UNDUH)) {
                return MainActivity.obj("status", 404, "manual", manual);
            }
            alamat = url;
            nama = apk;
            return MainActivity.obj("status", 200, "manual", manual, "versi", v, "catatan", j.optString("body", ""));
        } catch (Exception e) {
            return MainActivity.obj("status", 0, "manual", manual);
        } finally {
            if (h != null) h.disconnect();
        }
    }

    /** Mengunduh sampai selesai; dipanggil di thread kerja. Hasil: selesai, gagal, atau tandaTangan. */
    static String unduh(Context c) {
        if (berjalan || alamat.length() == 0) return "gagal";
        berjalan = true;
        try {
            DownloadManager dm = (DownloadManager) c.getSystemService(Context.DOWNLOAD_SERVICE);
            DownloadManager.Request r = new DownloadManager.Request(Uri.parse(alamat))
                    .setTitle(nama)
                    .setMimeType("application/vnd.android.package-archive")
                    .setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED);
            if (Build.VERSION.SDK_INT >= 29) {
                r.setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, nama);
            } else {
                r.setDestinationInExternalFilesDir(c, Environment.DIRECTORY_DOWNLOADS, nama);
            }
            long id = dm.enqueue(r);
            for (int i = 0; i < 1200; i++) { // paling lama 10 menit
                Thread.sleep(500);
                Cursor q = dm.query(new DownloadManager.Query().setFilterById(id));
                if (q == null) return "gagal";
                int st;
                try {
                    if (!q.moveToFirst()) return "gagal"; // dibatalkan pengguna
                    st = q.getInt(q.getColumnIndex(DownloadManager.COLUMN_STATUS));
                } finally {
                    q.close();
                }
                if (st == DownloadManager.STATUS_FAILED) return "gagal";
                if (st == DownloadManager.STATUS_SUCCESSFUL) {
                    if (Boolean.FALSE.equals(cocok(c, dm, id))) {
                        dm.remove(id);
                        return "tandaTangan";
                    }
                    return "selesai";
                }
            }
            return "gagal";
        } catch (Exception e) {
            return "gagal";
        } finally {
            berjalan = false;
        }
    }

    static void bukaUnduhan(Context c) {
        try {
            c.startActivity(new Intent(DownloadManager.ACTION_VIEW_DOWNLOADS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
        } catch (RuntimeException e) {
            // tidak ada layar Unduhan; notifikasi unduhan tetap ada
        }
    }

    /** true = cocok, false = TIDAK cocok, null = tidak bisa diperiksa (Android tetap memeriksa saat memasang). */
    @SuppressWarnings("deprecation")
    private static Boolean cocok(Context c, DownloadManager dm, long id) {
        File t = new File(c.getCacheDir(), "periksa.apk");
        try {
            ParcelFileDescriptor p = dm.openDownloadedFile(id);
            InputStream in = new FileInputStream(p.getFileDescriptor());
            FileOutputStream o = new FileOutputStream(t);
            byte[] buf = new byte[65536];
            int n;
            while ((n = in.read(buf)) > 0) o.write(buf, 0, n);
            o.close();
            in.close();
            p.close();
            PackageManager pm = c.getPackageManager();
            PackageInfo apk = pm.getPackageArchiveInfo(t.getAbsolutePath(), PackageManager.GET_SIGNATURES);
            if (apk == null) return null;
            if (!c.getPackageName().equals(apk.packageName)) return Boolean.FALSE;
            Signature[] a = apk.signatures;
            Signature[] b = pm.getPackageInfo(c.getPackageName(), PackageManager.GET_SIGNATURES).signatures;
            if (a == null || b == null || a.length == 0 || b.length == 0) return null;
            for (Signature x : a) for (Signature y : b) if (Arrays.equals(x.toByteArray(), y.toByteArray())) return Boolean.TRUE;
            return Boolean.FALSE;
        } catch (Exception e) {
            return null;
        } finally {
            t.delete();
        }
    }
}

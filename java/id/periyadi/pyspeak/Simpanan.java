package id.periyadi.pyspeak;

import android.content.Context;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.security.KeyStore;

import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/** Data di files/kv/*.json; kunci API dienkripsi AES-256-GCM dengan Android Keystore. */
final class Simpanan {
    private static final String ALIAS = "pyspeak-api";
    private final File dir;

    Simpanan(Context c) {
        dir = new File(c.getFilesDir(), "kv");
        dir.mkdirs();
    }

    private File berkas(String k) {
        if (!k.matches("[a-z0-9_-]{1,40}")) throw new IllegalArgumentException("nama");
        return new File(dir, k + ".json");
    }

    synchronized String baca(String k) {
        try {
            File f = berkas(k);
            if (!f.exists()) return "";
            FileInputStream in = new FileInputStream(f);
            ByteArrayOutputStream b = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            in.close();
            return b.toString("UTF-8");
        } catch (Exception e) {
            return "";
        }
    }

    /** Tulis ke berkas sementara lalu ganti nama, supaya data lama aman bila aplikasi mati di tengah. */
    synchronized boolean tulis(String k, String v) {
        try {
            File f = berkas(k);
            File t = new File(dir, k + ".tmp");
            FileOutputStream o = new FileOutputStream(t);
            o.write(v.getBytes("UTF-8"));
            o.getFD().sync();
            o.close();
            return t.renameTo(f);
        } catch (Exception e) {
            return false;
        }
    }

    synchronized void hapus(String k) {
        berkas(k).delete();
    }

    synchronized void hapusSemua() {
        File[] l = dir.listFiles();
        if (l != null) for (File f : l) f.delete();
        terbuka.clear();
    }

    private SecretKey kunci() throws Exception {
        KeyStore ks = KeyStore.getInstance("AndroidKeyStore");
        ks.load(null);
        if (!ks.containsAlias(ALIAS)) {
            KeyGenerator g = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
            g.init(new KeyGenParameterSpec.Builder(ALIAS,
                    KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .setKeySize(256).build());
            g.generateKey();
        }
        return (SecretKey) ks.getKey(ALIAS, null);
    }

    /** Kunci yang sudah terbuka selama aplikasi berjalan, supaya Keystore tidak dipanggil tiap permintaan. */
    private final java.util.HashMap<String, String> terbuka = new java.util.HashMap<String, String>();

    synchronized boolean tulisKunci(String p, String v) {
        terbuka.remove(p);
        for (int i = 0; i < 3; i++) {
            try {
                Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
                c.init(Cipher.ENCRYPT_MODE, kunci());
                byte[] d = c.doFinal(v.getBytes("UTF-8"));
                String isi = Base64.encodeToString(c.getIV(), Base64.NO_WRAP) + ":"
                        + Base64.encodeToString(d, Base64.NO_WRAP);
                // Baca balik: jangan bilang tersimpan sebelum terbukti bisa dibuka lagi.
                if (tulis("kunci-" + p, isi) && v.equals(buka(p))) {
                    terbuka.put(p, v);
                    return true;
                }
            } catch (Exception e) {
                // Keystore bisa gagal sesaat; coba lagi
            }
            tunggu();
        }
        return false;
    }

    synchronized String bacaKunci(String p) {
        String v = terbuka.get(p);
        if (v != null) return v;
        if (!adaBerkasKunci(p)) return "";
        for (int i = 0; i < 4; i++) {
            try {
                v = buka(p);
                if (v.length() > 0) {
                    terbuka.put(p, v);
                    return v;
                }
            } catch (Exception e) {
                // Keystore bisa belum siap sesaat setelah HP dibuka; coba lagi
            }
            tunggu();
        }
        return "";
    }

    /** 0 = belum ada kunci, 1 = siap dipakai, 2 = tersimpan tetapi tidak bisa dibuka. */
    int keadaanKunci(String p) {
        if (!adaBerkasKunci(p)) return 0;
        return bacaKunci(p).length() > 0 ? 1 : 2;
    }

    private boolean adaBerkasKunci(String p) {
        return berkas("kunci-" + p).exists();
    }

    private String buka(String p) throws Exception {
        String[] s = baca("kunci-" + p).split(":");
        if (s.length != 2) return "";
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE, kunci(), new GCMParameterSpec(128, Base64.decode(s[0], Base64.NO_WRAP)));
        return new String(c.doFinal(Base64.decode(s[1], Base64.NO_WRAP)), "UTF-8");
    }

    private static void tunggu() {
        try {
            Thread.sleep(150);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}

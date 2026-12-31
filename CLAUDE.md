# PY-Speak: aturan kerja

1. Sumber tunggal: GitHub `periyad1/PY-Speak`, branch `main`, setelah repo diterbitkan. Versi ada di `VERSION`.
2. APK rilis hanya dirakit GitHub Actions dengan kunci dari secret. Jangan mengganti kunci: pembaruan tidak akan bisa dipasang.
3. Tanpa Gradle, Java 8 tanpa lambda, target SDK 35, API di atas 23 lewat refleksi atau teks.
4. Jangan menambah REQUEST_INSTALL_PACKAGES (memicu blokir Play Protect).
5. Semua teks dari AI atau pengguna harus lewat `e()` sebelum masuk HTML.
6. Tidak meniru nama, logo, foto, atau materi Loora.

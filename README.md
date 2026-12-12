# Kalkulator Flutter

Aplikasi kalkulator sederhana untuk belajar Flutter. Satu source code dapat
dijalankan di browser dan perangkat Android/iOS.

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang, lalu jalankan perintah berikut dari folder
proyek:

```bash
flutter pub get
```

### Browser

```bash
flutter run -d chrome
```

Untuk membuat versi web siap deploy:

```bash
flutter build web
```

### Perangkat Android

Aktifkan **Developer options** dan **USB debugging** di perangkat, hubungkan ke
komputer, lalu pilih perangkat yang terdeteksi:

```bash
flutter devices
flutter run -d <device-id>
```

Untuk membuat APK:

```bash
flutter build apk
```

Untuk iPhone/iPad, buka folder `ios` menggunakan Xcode di macOS dan jalankan
aplikasi ke perangkat atau simulator dari sana.

## Mengenal source code

Source utama ada di `lib/main.dart`:

- `CalculatorApp` menyiapkan tema dan halaman aplikasi.
- `CalculatorPage` menampilkan layar kalkulator.
- `_CalculatorPageState` menyimpan angka dan operator yang dipilih. Tombol
  memanggil `setState`, sehingga Flutter menggambar ulang tampilan dengan nilai
  terbaru.
- `_calculate` menjalankan operasi dasar: tambah, kurang, kali, dan bagi.
- `_buildDisplay`, `_buildKeypad`, dan `_buildButton` menyusun tampilan layar
  serta tombol.

Tombol `AC` menghapus semua input, `±` mengubah tanda angka, dan `%` membagi
angka yang sedang tampil dengan 100. Pembagian dengan nol menampilkan pesan
error; tekan angka atau `AC` untuk melanjutkan.

Jalankan tes dan pemeriksaan kode dengan:

```bash
flutter test
flutter analyze
```

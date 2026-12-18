# WeatherNow

WeatherNow adalah aplikasi cuaca Flutter yang dilanjutkan dari tugas UTS. Aplikasi dapat mencari cuaca berdasarkan nama kota atau mengambil koordinat perangkat, lalu menampilkan kondisi saat ini dan detail prakiraan.

## Fitur utama

- Mencari cuaca sebuah kota menggunakan geocoding Open-Meteo.
- Mengambil koordinat perangkat dengan izin lokasi saat aplikasi digunakan.
- Menampilkan suhu, kondisi cuaca, kelembapan, angin, dan curah hujan.
- Menangani kondisi memuat, berhasil, gagal, izin ditolak, layanan lokasi mati, dan percobaan ulang.
- Membuka halaman Detail Prakiraan dari halaman utama.
- Menampilkan prakiraan per jam hingga 12 jam dan prakiraan harian selama 5 hari.

## Halaman baru untuk UAS

Tombol **Lihat detail prakiraan** pada kartu cuaca membuka route `ForecastDetailScreen` menggunakan `Navigator.push` dan membawa objek `WeatherReport` yang sama dari halaman utama. Halaman tersebut menyajikan prakiraan per jam, prakiraan 5 hari, suhu terasa, kelembapan, kecepatan angin, dan curah hujan.

## Teknologi dan package

- Flutter dan Dart.
- `http` untuk permintaan REST ke Open-Meteo.
- `geolocator` untuk mengambil koordinat perangkat dan mengelola izin lokasi.
- Open-Meteo Geocoding API dan Forecast API.

## Menjalankan aplikasi

1. Pasang Flutter SDK dan Android SDK.
2. Dari folder proyek, jalankan `flutter pub get`.
3. Hubungkan perangkat Android atau jalankan emulator.
4. Jalankan `flutter run`.
5. Untuk fitur lokasi, izinkan akses lokasi saat aplikasi meminta izin dan aktifkan layanan lokasi perangkat.

Di Android, aplikasi menggunakan izin internet serta lokasi saat digunakan. Pengguna masih dapat mencari kota secara manual jika tidak memberikan izin lokasi.

## Verifikasi dan screenshot

- `flutter analyze`: tidak ada temuan.
- `flutter test`: 16 tes lulus.
- APK debug tersedia di `artifacts/WeatherNow-debug.apk`.
- Tiga gambar di folder `screenshots/` adalah capture hasil render Flutter widget test pada viewport ponsel. Tes memakai data fixture; gambar tersebut bukan screenshot emulator, tidak menguji GPS perangkat, dan tidak menggunakan respons API langsung.

Untuk bukti perangkat dan data live, aktifkan Android Emulator dengan akselerasi perangkat keras atau gunakan ponsel Android; lalu uji izin GPS dan koneksi Open-Meteo.

## Catatan pengumpulan

Sebelum dikumpulkan, unggah source ini ke repositori GitHub baru yang bersifat publik dan unggah laporan PDF ke Google Drive dengan akses Anyone with the link. Kedua tautan pengumpulan belum dibuat.

## Sumber data

- Open-Meteo Forecast API: https://open-meteo.com/en/docs
- Open-Meteo Geocoding API: https://open-meteo.com/en/docs/geocoding-api
- Dokumentasi package geolocator: https://pub.dev/packages/geolocator
- Dokumentasi Flutter navigation: https://docs.flutter.dev/ui/navigation

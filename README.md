# E-Learning

Aplikasi Flutter sederhana untuk assessment Flutter Developer Track B. Student dapat melihat course,
membuka detail, memilih lesson, dan memutar video.

## Requirement

- Flutter 3.47.8 (Dart 3.13.7)
- Android SDK dan perangkat/emulator Android
- Koneksi internet untuk memutar video YouTube

## Menjalankan aplikasi

```bash
flutter pub get
flutter run
```

Nama aplikasi: `E-Learning`  
Android application ID: `com.ahmadabuhasan.afindoinf`

## Sumber data

Data course dan lesson berada di `assets/data/courses.json`. File ini dimuat oleh
`CourseRepository`, lalu dipetakan ke model `Course` dan `Lesson`. Data tersedia secara lokal dan
tidak memerlukan API, akun, atau API key.

Lesson memakai ID video YouTube dari seri tutorial resmi Flutter. Pemutaran dilakukan dengan package
`youtube_player_iframe`; video memerlukan koneksi internet. Package `get` digunakan untuk state dan
routing.

Untuk mengganti JSON lokal dengan API, `CourseRepository.getCourses()` menjadi tempat penggantian
sumber data. Model JSON yang digunakan saat ini:

```json
{
  "id": "flutter-intro",
  "title": "Mengenal Flutter",
  "summary": "Ringkasan singkat course.",
  "description": "Deskripsi course.",
  "lessons": [
    {
      "id": "first-steps-flutter",
      "title": "Langkah pertama dengan Flutter",
      "videoId": "sE1M2EayFes",
      "sourceUrl": "https://www.youtube.com/watch?v=sE1M2EayFes"
    }
  ]
}
```

Referensi video yang digunakan:

- [Welcome to the Dart and Flutter tutorial](https://www.youtube.com/watch?v=2kjp9yAKpT4)
- [First steps with Flutter](https://www.youtube.com/watch?v=sE1M2EayFes)
- [Anatomy of a widget](https://www.youtube.com/watch?v=gyBUnaojFDg)
- [Flutter layout and constraints](https://www.youtube.com/watch?v=z8bY3XVAzgI)

## Rancangan

Diagram sistem, model dan contoh data, alur pemutaran video, serta keputusan UI/UX tersedia di [
`docs/design.md`](docs/design.md).

## Asumsi dan keterbatasan

- Aplikasi mencakup sisi Student sesuai Track B; login dan aplikasi Admin tidak diminta.
- Data course/lesson memakai JSON lokal karena brief memperbolehkan static/mock data.
- Video berasal dari YouTube dan dapat berubah ketersediaan atau kebijakan embed-nya. Pemutaran
  memerlukan koneksi internet.
- `youtube_player_iframe` dipakai karena versi penggantinya memerlukan Flutter 3.50+/Dart 3.14+,
  lebih baru dari SDK proyek ini. Pertimbangkan migrasi player jika SDK Flutter proyek diperbarui.
- Tidak ada backend yang disertakan.

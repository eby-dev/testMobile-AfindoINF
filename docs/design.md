# Rancangan Sistem — E-Learning

## Model data

```text
Course
├── id: String
├── title: String
├── summary: String
├── description: String
└── lessons: List<Lesson>

Lesson
├── id: String
├── title: String
├── videoId: String
└── sourceUrl: String
```

Data contoh dan nilai `videoId` berada di `assets/data/courses.json`. `sourceUrl` menyimpan tautan
sumber untuk dokumentasi; player memakai `videoId`.

## Kontrak mock data

Mock menggunakan array JSON lokal. Setiap objek course memiliki `id`, `title`, `summary`,
`description`, dan array `lessons`. Setiap lesson memiliki `id`, `title`, `videoId`, dan
`sourceUrl`.

```json
[
  {
    "id": "flutter-intro",
    "title": "Mengenal Flutter",
    "summary": "Dasar Flutter untuk memulai aplikasi.",
    "description": "Pengenalan Flutter dan langkah awal belajar.",
    "lessons": [
      {
        "id": "first-steps-flutter",
        "title": "Langkah pertama dengan Flutter",
        "videoId": "sE1M2EayFes",
        "sourceUrl": "https://www.youtube.com/watch?v=sE1M2EayFes"
      }
    ]
  }
]
```

`CourseRepository.getCourses()` membaca asset dan memetakan respons ke model. Untuk API sungguhan,
ganti pembacaan asset di repository dengan HTTP request yang mengembalikan bentuk JSON yang sama;
model dan halaman dapat tetap digunakan.

## UI/UX yang diterapkan

- **Daftar course:** judul pengantar, kartu course dengan ringkasan dan jumlah lesson, serta status
  loading, kosong, dan error dengan aksi coba lagi.
- **Detail course:** judul, ringkasan, deskripsi, jumlah video, dan daftar lesson yang dapat
  dipilih.
- **Video lesson:** judul lesson, player rasio 16:9, daftar lesson untuk berpindah video, indikator
  loading, pesan error dengan aksi coba lagi, dan tombol kembali ke course.
- **Gaya visual:** Material 3, latar abu terang, teks biru gelap, aksen teal, kartu sudut membulat,
  dan jarak konsisten. Konten dibatasi lebarnya pada layar lebih lebar agar tetap mudah dibaca.
- **Alur:** daftar course → detail course → video lesson; pengguna dapat kembali atau memilih lesson
  lain.

## Komponen dan alur data

```mermaid
flowchart TD
  A[courses.json] --> B[CourseRepository]
  B --> C[CourseController - GetX]
  C --> D[Course list UI]
  D --> E[Course detail UI]
  E --> F[Lesson player UI]
  F --> G[YouTube IFrame player]
  G --> H[Loading, playback, atau error]
```

## Alur pemutaran

```mermaid
sequenceDiagram
  actor Student
  participant Detail as Course detail
  participant PlayerPage as Lesson player page
  participant YouTube as YouTube player

  Student->>Detail: Memilih lesson
  Detail->>PlayerPage: Membuka lesson dengan videoId
  PlayerPage->>YouTube: Membuat player dan memuat video
  YouTube-->>PlayerPage: Loading, siap, atau error
  Student->>YouTube: Play, pause, atau seek
  Student->>PlayerPage: Memilih lesson lain atau kembali
  PlayerPage->>YouTube: Menutup player/controller
```

## Keputusan teknis

- Flutter dan Dart untuk aplikasi mobile Student.
- GetX mengelola state course list dan navigasi. Repository membaca JSON agar sumber data dapat
  diganti tanpa memindahkan logika ke UI.
- `youtube_player_iframe` memutar video YouTube melalui IFrame Player API. ID video disimpan pada
  data lesson; tidak menggunakan YouTube Data API atau API key.
- Versi player dipilih agar kompatibel dengan Flutter 3.47.8. Package penerusnya memerlukan Flutter
  yang lebih baru, jadi migrasi player perlu dipertimbangkan saat SDK proyek diperbarui.
- Controller YouTube dimiliki halaman lesson. Saat lesson berganti, controller lama ditutup; saat
  halaman ditutup, controller ditutup dari `dispose`.
- Controller/player menampilkan status loading dan error. Kontrol play, pause, dan seek disediakan
  oleh player YouTube.

## Asumsi dan batasan

- JSON lokal adalah mock data yang diperbolehkan brief; tidak ada backend course pada scope ini.
- Video tutorial dipilih dari kanal resmi Flutter dan diputar melalui koneksi internet.
- Jika video dihapus, dibatasi, atau tidak mengizinkan embed, player menampilkan error.
- Tidak ada autentikasi atau akun demo karena tidak termasuk fitur wajib Track B.

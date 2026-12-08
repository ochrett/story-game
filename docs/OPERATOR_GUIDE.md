# RUANG 10 — Panduan Operator

Untuk orang yang memegang mesin saat pameran: orang yang menjawab "ini apa, kenapa begitu" dan
yang mengeluarkan game dari keadaan macet. Ini **bukan** panduan bermain atau walkthrough. Isinya
perilaku teknis game dan alat pemulihannya.

Dua aturan sebelum apa pun:

1. **Jangan pernah memperbaiki softlock dengan me-restart seluruh game kalau ada cara yang lebih
   murah.** Bagian 2 diurutkan dari paling murah ke paling mahal. Selalu pakai cara paling atas di
   daftar itu yang berhasil — dan sejak v10 urutan itu dimulai dari `/recover`, bukan dari mematikan
   game.
2. **Pemain tidak boleh melihat debug overlay.** Itu untuk Anda. Matikan sebelum menyerahkan
   keyboard kembali — `F1 + F2 + F3`.

---

## Bagian 0 — Sebelum pintu dibuka (5 menit)

### Jalankan game dengan flag operator

Flag `--dev` menambahkan baris **Developer jump** (pemilih bab + beat) ke menu pause. Tanpa flag
itu, baris tersebut tidak dibuat sama sekali. Jalankan dengan flag itu sekali di awal hari:

```
# dari folder proyek, dengan build Godot editor
godot --path . -- --dev

# dari build hasil export, di jendela konsol
RUANG10.exe -- --dev
```

Perhatikan tanda strip gandanya. Semua yang ada setelah `--` diteruskan ke game; game hanya mencari
`--dev` di posisi itu.

> Menjalankannya dari jendela konsol sepadan usahanya: game mencetak satu baris diagnostik untuk
> setiap beat, penyimpanan, pergantian scene, dan peluncuran Lazarus. Kalau ada masalah di panggung,
> log itulah cara Anda tahu apa yang terjadi. Tidak ada penampil log di dalam game.

### Periksa lima hal ini sebelum pengunjung pertama

| Pemeriksaan | Caranya | Yang diharapkan |
| --- | --- | --- |
| Debug overlay berfungsi | Tekan `F1`, `F2`, `F3` bersamaan dalam satu detik | Panel muncul di kanan atas, konsol di kanan bawah |
| FPS sehat | Baca baris paling atas panel | Hijau, di atas 55. Kuning 30–55, merah di bawah 30 |
| Audio terdengar | Menu utama, lalu Settings → geser Master | Slider merespons langsung |
| Kursor terlihat | Gerakkan mouse | Panah sistem, tidak tersembunyi |
| Kecepatan normal | Buka konsol (`/`) dan ketik `/speed` | Jawaban menampilkan `player walk 4.1 m/s` |

Tekan kombinasi yang sama lagi untuk menutup overlay. **Kalau ada pemeriksaan yang gagal,
perbaiki sekarang** — semuanya perbaikan lima detik jam 9 pagi dan lima menit memalukan jam 2 siang.

### Jangan disentuh

| Hal | Alasannya |
| --- | --- |
| `Esc` saat kartu minigame terbuka | Menutup kartu secara diam-diam dan melewati teka-tekinya. Berguna saat darurat (Bagian 2), fatal kalau tidak sengaja. |
| `/speed` lalu menutup overlay | `/speed` **tidak** dikembalikan saat overlay ditutup. Indah akan berjalan secepat nilai terakhir. Kembalikan dengan `/speed 4.1` sebelum menyerahkan keyboard. |
| `R` dan `T` | Terikat di `project.godot` sebagai `weather_debug` / `time_debug`, tetapi **tidak ada satu pun skrip yang membacanya**. Tidak melakukan apa pun. Jangan janjikan tombol cuaca ke pemain. |
| Flag `--rain`, `--dusk`, `--night` | **Sejak v10 tidak berfungsi.** Flag itu hanya dibaca `scripts/world.gd`, dan skrip tersebut sudah tidak dipakai scene mana pun (scene utama memakai `scripts/village_builder.gd`). Jangan menjanjikannya. Untuk menguji cuaca saat persiapan, lihat tabel alat uji di Referensi. |
| Menghapus file di `%APPDATA%` | Itu file save. Lihat Bagian 2, kasus S8, untuk cara yang resmi. |

---

## Bagian 1 — Pertanyaan teknis dan masalah

### 1.1 Yang akan ditanyakan pemain (dan jawabannya)

Ini pertanyaan "sebenarnya saya sedang lihat apa". Jawab dengan yakin — jawaban ragu membuat demo
terlihat rusak.

**"Kenapa ada jendela kedua di taskbar?"**
Itu Lazarus (`LazarusProgram\RUANG10Guide.exe`), aplikasi panduan pendamping yang dijalankan game
sekali saat boot dan ditutup saat game keluar. Kedua program tidak berbagi data — tidak bisa
memengaruhi game atau save. Kalau gagal dijalankan, game tetap normal; konsol mencetak
`LAZARUS companion not found at ...` dan itu tidak berbahaya.

**"Kenapa kameranya seperti itu / kenapa melengkung?"**
Disengaja. Seluruh desa dirender lewat satu shader dunia melengkung supaya terlihat seperti diorama
lukisan lembut, bukan scene 3D datar; cakrawala memang membengkok ke atas di tepi layar. Kameranya
adalah rig orang-ketiga dengan boom tetap (FOV 40°, pitch ke bawah 12°) supaya framing-nya sama di
semua tempat. Ini bukan proyeksi rusak.

**"Kenapa bayangannya kasar / kenapa tidak ada bayangan?"**
Dua hal berbeda. Di luar ruangan pada hari cerah ada bayangan matahari biasa, dengan bayangan blob
yang dilukis di bawah setiap karakter dan properti supaya tetap terbaca. Saat hujan, di dalam
ruangan, dan setelah `/perf low`, bayangan matahari dimatikan dengan sengaja demi kecepatan — blob-nya
tetap ada. Ini arah seninya, bukan fitur grafis yang hilang; jangan menawarkan "menyalakan
bayangannya" kecuali FPS-nya sedang merah (lihat `/perf`).

**"Kenapa matahari dan bulannya terbit lalu terbenam di arah yang sama?"**
Disengaja. Matahari bergerak di busur pendek yang selalu menghadap kamera (lebar 32°, puncak 30°),
jadi pemain selalu melihat terbit *dan* terbenam di depan matanya. Ini kompromi yang dipilih sadar
demi keterbacaan, bukan salah perhitungan astronomi. Jangan dijelaskan sebagai bug.

**"Kenapa ada kilat ungu dan layar ikut menyala?"**
Itu badai di Bab 2, beat 2.4. Kilatnya sengaja ungu, dan kilatnya menerangi seluruh langit serta
menembus jendela gereja — jadi saat Indah duduk di bangku gereja, ruangan ikut berkedip ungu dan
guruhnya menyusul 0.7–1.9 detik kemudian. Rinciannya ada di 1.3.

**"Kenapa ada lingkaran cahaya di depan matahari yang lalu hilang?"**
Itu flare lensa pagi. Hanya muncul saat matahari masih rendah, masih di dalam layar, dan tidak
terhalang apa pun. Kalau Anda berjalan ke balik atap, ke dalam ruangan, atau matahari naik, flare-nya
hilang — itu memang perilaku yang benar.

**"Kenapa kursor mouse selalu terlihat?"**
Mode jelajah bebas digerakkan keyboard, jadi kursor sengaja dibiarkan terlihat. Build lama
menyembunyikannya dan pemain terjebak dengan kursor mati setelah kuis; itu sudah dihapus.

**"Kontrolnya apa?"**
`WASD` gerak, `Shift` lari, `E` interaksi, `Esc` pause. Di atas sepeda (Bab 3): `W` mengayuh, `S`
rem/mundur, `A`/`D` belok. Semuanya
juga tercetak di bagian bawah kartu menu utama. Interaksi selalu `E` di semua bab — tidak ada yang
perlu dipelajari ulang di tengah cerita.

**"Bisa dimainkan fullscreen?"**
Bisa — pause atau menu utama → Settings → tombol **Window** berganti Windowed/Fullscreen. Langsung
berlaku dan tersimpan. Kalau menunya tidak bisa dijangkau, `/fullscreen` di konsol debug melakukan
hal yang sama dan menulis setting yang sama.

**"Bisa mempercepat teksnya?"**
Bisa — Settings → **Text speed** berganti Normal / Fast / Instant. Tersimpan. Ini permintaan
aksesibilitas yang paling sering muncul; tawarkan sebelum diminta.

**"Save saya di mana? Bisa kembali?"**
Satu slot save, otomatis tersimpan di awal setiap beat dan saat bab selesai. `Continue` di menu
utama melanjutkan dari beat terakhir. Ada **Chapter Select** di menu utama yang bisa memutar ulang
beat mana pun — tetapi baca peringatannya di Bagian 2 sebelum dipakai.

**"Ini online / mengumpulkan data?"**
Tidak. Sepenuhnya offline, tanpa panggilan jaringan, tanpa akun. Settings dan progres hanya dua
file lokal.

### 1.2 Masalah, menurut gejala

Kerjakan dari atas ke bawah. Kolom pertama adalah yang benar-benar Anda lihat.

#### Tidak ada apa pun muncul / game tidak menyala

| Pemeriksaan | Perbaikan |
| --- | --- |
| Jendela terbuka lalu langsung tertutup | Jalankan dari konsol dan baca baris terakhirnya. Kegagalan renderer atau driver tercetak di sana sebagai `ERROR: ...` sebelum game berjalan; itulah penyebabnya. |
| `Failed to initialize driver` / `No support for any of the suitable shader models` | Mesin tidak punya driver GPU yang layak untuk Direct3D 12 (renderer Windows proyek ini). Perbarui driver GPU dulu. Kalau tidak bisa, coba renderer Vulkan — perhatikan ini flag **engine**, jadi diletakkan *sebelum* `--`: `godot --path . --rendering-driver vulkan -- --dev` |
| Tidak ada apa pun, jendela tidak muncul | Periksa taskbar dan monitor kedua — jendelanya mungkin di luar layar. `Win + Shift + ←/→` menariknya kembali. |
| Mesin tidak punya GPU diskret | Perkirakan FPS rendah. Perkecil ukuran jendela (Settings tidak menyediakan resolusi; ubah ukuran lewat sudut jendela) dan tutup aplikasi lain yang berat GPU. |

#### Layar hitam tetapi game berjalan

Hampir selalu fade scene yang tertangkap di tengah transisi. Tekan `Esc`. Kalau kartu pause muncul,
game masih hidup: pilih **Resume**. Fade selesai dan scene muncul. Kalau `Esc` sama sekali tidak
merespons, Anda sedang di dalam cutscene (lihat 1.3) — tunggu, atau pakai `/recover` (Bagian 2, S5).

#### Frame rate buruk

Langkah termurah dulu: buka overlay, buka konsol, ketik **`/perf low`**. Itu menurunkan resolusi 3D
ke 60%, mematikan anti-aliasing dan bayangan matahari, dan biasanya menyelamatkan sisa hari itu.
Jangan lupa `/perf high` setelah FPS-nya kembali aman — `/perf high` mengembalikan persis pengaturan
sebelumnya, jadi aman dipakai di tengah jam pameran.

Kalau belum cukup, baca panelnya. Warnanya berkode: hijau di atas 55 FPS, kuning 30–55, merah di bawah
30. Lalu lihat dua angka spesifik:

- **Draw calls** — merah kalau di atas anggaran 350. Artinya terlalu banyak geometri di layar.
  Pindahkan pemain ke tempat yang lebih sederhana (ke dalam ruangan, atau menghadap tanah) dan
  angkanya membaik.
- **Grafik FPS** — satu penurunan tajam berarti pemuatan scene atau transisi pintu; itu normal dan
  pulih sendiri. Garis rendah yang bertahan lama berarti mesinnya, bukan game-nya.

Kalau tetap merah: tutup aplikasi lain, pastikan mesin memakai daya listrik dan tidak dalam mode GPU
hemat daya, dan periksa apakah laptop kepanasan di permukaan lembut.

#### Tidak ada suara, atau suaranya salah

1. Settings → geser **Master** ke kanan. Ini setting yang tersimpan, jadi sesi sebelumnya mungkin
   meninggalkannya di nol.
2. Periksa perangkat keluaran OS — mencolokkan headphone bisa diam-diam mengganti perangkat default.
3. Ada empat slider terpisah (Master, Music, Ambience, Sound effects). *Ambience* yang hilang
   padahal musik jalan berarti slider-nya di nol, bukan bug.
4. Tidak ada audio sama sekali padahal game normal: driver audio gagal saat boot. Restart game.

> Hujan dan guruh memakai bus *Ambience*. Kalau efek suara lain terdengar tetapi badai bab 2
> senyap, hampir pasti slider Ambience yang di nol.

#### Jendela macet fullscreen dan tidak bisa ke desktop

`Esc` → Settings → tombol **Window** → Windowed. Kalau menu pause tidak bisa diakses (cutscene),
buka overlay dengan `F1 + F2 + F3` lalu ketik `/fullscreen`. Kalau overlay juga tidak mau muncul,
`Alt + Tab`, atau `Alt + F4` untuk menutup lalu jalankan ulang. Setting-nya tersimpan, jadi
kembalikan ke Fullscreen setelahnya kalau acara membutuhkannya.

#### Kursor mouse hilang

`Esc` → **Resume** mengembalikannya. Kursor diaktifkan ulang oleh setiap penutupan pause, setiap
penutupan minigame, dan setiap pergantian scene, jadi ini seharusnya tidak terjadi — kalau terjadi,
`/recover` di konsol debug mengembalikannya tanpa memuat ulang apa pun.

#### Teks mengetik tidak sinkron / dialog terasa macet

Klik, tekan `E`, `Space`, atau `Enter` — keempatnya memajukan dialog. Tekanan pertama menyelesaikan
pengetikan, tekanan kedua memajukan. Kalau tetap tidak bergerak, `Esc` → Resume, lalu `/recover`.
Kalau pil pilihan sedang tampil, dialog menunggu *klik tombol*, dan keyboard saja tidak akan
melewatinya.

---

### 1.3 Perilaku yang terlihat seperti bug tetapi bukan

Layak dihafal, karena akan terjadi di panggung.

**`Esc` tidak melakukan apa pun selama cutscene.** Memang begitu desainnya. `SceneFlow` menolak
membuka menu pause selama kamera dimiliki cutscene, supaya kartu pause tidak menutupi shot terskrip.
Cutscene selalu berakhir sendiri. Sejak v10 cutscene yang benar-benar macet **bisa** diselamatkan
dari dalam game dengan `/recover` (S5) — tidak perlu lagi menutup paksa game.

**`Esc` menutup kartu minigame seketika dan tanpa suara.** Setiap kuis, demo, dan jendela bacaan
mendengarkan `Esc` sebagai lompatan pengembang tersembunyi. Kartunya hilang, bab berlanjut seolah
sudah diselesaikan. Ini pintu darurat Anda dari minigame macet — dan alasan Anda menjauhkan tangan
dari `Esc` saat pemain sedang membaca teka-teki.

**Kartu bacaan menolak ditutup selama beberapa detik.** Beberapa kartu demo menonaktifkan tombol
tutupnya sampai timernya habis, dan menampilkan "Read this through — it can be skipped in N s". Itu
pengaturan tempo yang disengaja, bukan tombol rusak. `Esc` melewatinya.

**Hujan tidak sampai ke dalam ruangan, tetapi kilatnya sampai.** Sejak v10, interior menyembunyikan
air hujan dan batang kilatnya (supaya tidak ada hujan di dalam gereja), sementara kilat langit dan
guruhnya tetap berjalan. Jadi ruangan bisa berkedip ungu tanpa setetes air pun terlihat. Itu
disengaja.

**Langit berubah sendiri di tengah bab.** Setiap beat meminta "moment" cuaca bernama (pagi, gerimis,
badai, senja, malam), dan peralihannya memakan beberapa detik. Perubahan mendadak dari terang ke
sore di pintu keluar sekolah, misalnya, adalah bagian naskah. `/moment` tidak ada di game — jangan
menjanjikan tombol cuaca.

---

## Bagian 2 — Pemulihan: debug overlay dan softlock

### 2.1 Membuka overlay

Tekan **`F1` + `F2` + `F3`** — ketiganya, dalam urutan apa pun, dalam satu detik. Panel muncul di
kanan atas dan konsol di kanan bawah. Kombinasi yang sama menutupnya.

| Tombol | Aksi |
| --- | --- |
| `F1`+`F2`+`F3` | Buka / tutup seluruh overlay |
| `F4` | Ciutkan panel jadi bar FPS ringkas (tombol `−` / `+` juga sama) |
| `/` | Buka konsol perintah (hanya saat overlay terlihat) |
| `Esc` | Tutup konsol |
| `Up` / `Down` | Riwayat perintah |
| `Tab` | Melengkapi nama perintah, atau `true` / `false` |
| Klik-kanan tahan | Melihat sekeliling saat freecam, atau mengorbit saat `camera_unlock` aktif |
| Roda mouse | Zoom saat `camera_unlock` aktif. **Tidak** mengubah kecepatan gerak |

Panel transparan terhadap mouse kecuali tombol kecil untuk menciutkan, jadi tidak pernah mencuri
klik yang ditujukan ke game. Konsol bersifat interaktif dan **membekukan pemain selama konsol
mendapat fokus** — itu berguna: cara menahan game tetap diam selagi Anda berpikir.

**Menutup overlay mengembalikan semua mode kamera dan gerak ke normal.** Begitu juga setiap
pergantian scene (konsol menulis `Scene changed: debug movement modes returned to normal.`). Anda
tidak bisa meninggalkan game dalam keadaan kamera terbajak secara tidak sengaja. Yang **tidak**
dikembalikan hanyalah `/speed` dan `/perf` — keduanya harus dibalik sendiri.

### 2.2 Perintahnya

Hanya ini yang ada. Selain itu akan mencetak `Unknown command`.

| Perintah | Fungsinya |
| --- | --- |
| `/recover` | **Tombol pemulih utama.** Mengembalikan kontrol, kamera, pause, dialog, gelembung, kursor, cutscene yang macet, dan semua mode debug. Tidak menyentuh progres cerita. |
| `/unstuck` | Memindahkan Indah ke posisi terakhir ia berdiri di lantai. Menolak kalau belum ada sampel. |
| `/restart` | Memuat ulang **beat saat ini** dari awal, di sesi yang sama. Flag cerita dan save tetap; item dan prasyarat beat dipasang ulang otomatis. |
| `/next` | Lompat ke beat berikutnya di bab ini (memakai jalur yang sama dengan `/restart`). Berhenti di beat terakhir. |
| `/perf low` / `/perf high` | Preset darurat FPS: resolusi 3D 60%, anti-aliasing dan bayangan matahari mati. `high` mengembalikan persis pengaturan sebelumnya. |
| `/fullscreen` | Berganti windowed/fullscreen, menulis setting yang sama dengan menu Settings. |
| `/freecam true` | Melepas kamera. Indah tetap di tempatnya. Anda terbang berkeliling untuk memeriksa. |
| `/fly true` | Indah terbang, **tabrakan tetap aktif** — dia masih tidak bisa menembus dinding. |
| `/noclip true` | Indah terbang **menembus segalanya** — dinding, lantai, properti. |
| `/camera_unlock true` | Mengganti shot tetap dengan orbit klik-kanan + zoom roda, mengelilingi Indah. |
| `/speed <1-200>` | Kecepatan gerak Indah **dan** freecam/fly/noclip, dalam m/s. |
| `/help [perintah]` | Daftar perintah, atau penjelasan satu perintah. |
| `/clear` | Bersihkan keluaran konsol. |

Mengetik perintah tanpa argumen akan meminta argumen, bukan error: `/noclip` saja akan menjawab
`noclip is false · usage: /noclip <true|false>`. Itu cara tercepat memeriksa mode apa yang sedang
aktif tanpa mengubah apa pun. `/speed` tanpa angka menampilkan kecepatan yang sedang berlaku.

`true|false` juga menerima `on|off`, `yes|no`, `1|0`.

Freecam, fly, dan noclip **saling meniadakan** — menyalakan satu mematikan yang lain.
`camera_unlock` hanya soal kamera, jadi bisa digabung dengan salah satunya.

**Terbang:** `WASD` untuk bergerak, `Space` / `Shift` untuk naik dan turun, tarik klik-kanan untuk
melihat. Roda tidak lagi mengubah kecepatan dalam mode apa pun — pakai `/speed` untuk itu. Kalau
`camera_unlock` juga aktif, roda men-zoom orbit.

**Kecepatan itu lengket.** `/speed 30` membuat Indah *berjalan secepat mobil* setelah Anda menutup
overlay. Selalu kembalikan dengan `/speed 4.1` (nilai bawaan: jalan 4.1 m/s, lari 6.2 m/s) sebelum
menyerahkan keyboard.

### 2.3 Buku panduan softlock

Temukan gejalanya, ikuti langkahnya **berurutan**, berhenti begitu pemain bisa bergerak lagi. Semua
langkah bisa dibalik kecuali dua yang terakhir, yang sudah ditandai.

---

**S1 — Pemain tersangkut di dalam dinding, properti, atau di bawah lantai**

Yang paling sering. Seseorang berjalan menembus geometri saat transisi pintu.

1. `/unstuck`. Paling murah: mengembalikan ke posisi terakhir ia berdiri di lantai, biasanya dalam
   satu detik dan tanpa memuat ulang apa pun.
2. Kalau ditolak ("No safe grounded position has been recorded here yet"), `/recover` lalu gerakkan
   dia sedikit; sampel posisi diambil selama permainan normal berjalan.
3. Kalau masih tersangkut: `/noclip true`, terbang keluar dengan `Space` + `WASD` sampai Indah jelas
   berada di ruang terbuka, lalu `/noclip false`.
4. Kalau tetap tersangkut: `/restart` untuk memuat ulang beat ini dari awal.

> Mematikan noclip *selagi masih di dalam geometri* bisa membuatnya tersangkut lagi. **Capai ruang
> terbuka dulu**, baru matikan.

---

**S2 — Kamera macet, berputar, atau tidak mengikuti pemain**

Biasanya cutscene mengembalikan kamera dengan buruk.

1. `/recover`. Satu perintah ini membongkar keadaan kamera debug, menutup cutscene yang masih
   menggantung, dan mengembalikan rig orang-ketiga. Ini perbaikan kamera yang paling sering benar.
2. Kalau gagal: `/camera_unlock true`, lalu segera `/camera_unlock false`. Panggilan kedua membongkar
   kamera debug dan mengembalikan rig asli.
3. Kalau gagal: `Esc` → **Resume**.
4. Kalau masih gagal: `/restart` untuk memuat ulang beat dengan scene bersih. Biayanya beberapa detik
   pengulangan, tidak lebih. (Memilih `Back to Main Menu` → `Continue` juga bisa, tetapi lebih mahal
   dan lebih lambat.)

> `/camera_unlock true` saat freecam aktif akan diam-diam mematikan freecam. Kalau tadi Anda memakai
> freecam untuk melihat-lihat, nyalakan lagi setelahnya.

---

**S3 — Pemain tidak bisa bergerak / tidak bisa interaksi, padahal game jelas berjalan**

Kontrolnya terkunci. Ada sesuatu yang mematikannya dan tidak menyalakannya kembali.

1. Tunggu tiga detik — cutscene mungkin sedang di tengah serah-terima.
2. `/recover`. Ini cara termurah dan paling sering menyelesaikannya: mengembalikan kontrol, kalau
   perlu menutup cutscene, dan membebaskan kursor.
3. Kalau game berjalan tetapi beku tanpa dialog dan tanpa cutscene, `/restart`.

---

**S4 — Kartu minigame atau kuis macet dan bab tidak mau lanjut**

Director sedang menunggu hasil yang tidak akan pernah dikirim kartu itu.

1. Tekan `Esc`. **Ini menutup kartu diam-diam dan membiarkan bab berlanjut** — itulah lompatan
   pengembang yang dimaksudkan dan perbaikan tercepat sejauh ini.
2. Kalau `Esc` tidak melakukan apa pun, kartunya bukan penghalangnya — periksa cutscene (**S5**).
3. Kalau kartu tertutup tetapi bab masih menunggu, beat-nya sendiri yang macet: `/restart`.

> Lakukan ini hanya kalau kartunya benar-benar macet. Melewati teka-teki dengan sengaja mengubah
> pengalaman pemain, dan Anda tidak seharusnya melakukannya untuk "menghemat waktu" tanpa diminta.

---

**S5 — Cutscene macet: tidak ada kotak dialog, kamera tidak bergerak, `Esc` tidak melakukan apa pun**

Menu pause sengaja dinonaktifkan selama cutscene, jadi `Esc` mati di sini. Overlay **tidak** ikut
mati — hanya `Esc` yang ditolak.

1. Tunggu ~15 detik. Cutscene menahan shot tanpa teks, dan shot yang ditahan terlihat persis sama
   dengan macet.
2. Buka overlay (`F1 + F2 + F3`, lalu `/`) dan ketik **`/recover`**. Itu mengakhiri cutscene yang
   menggantung dan mengembalikan kontrol. Biasanya cukup sampai di sini.
3. Kalau kontrol kembali tetapi beat tidak bergerak lagi (objektif tidak berubah), ketik `/restart`.
   Beat dimuat ulang dari awal; pemain mengulang potongan ini saja.
4. Kalau `/restart` tidak mau jalan, `Alt + F4`, jalankan ulang dengan `-- --dev`, lalu `Esc` →
   **Developer jump** → pilih bab dan beat yang sama → **Jump**.

---

**S6 — Pemain ada di tempat yang salah: pintu tidak berfungsi, atau dia keluar dari scene**

1. `/unstuck` — kalau ia baru saja keluar dari ruangan, ini mengembalikannya ke lantai terakhir yang
   aman.
2. Kalau perlu dipindahkan lebih jauh: `/fly true`, terbang kembali ke tempat yang diharapkan cerita.
   Panel overlay menunjukkan **room** saat ini, jadi Anda bisa memastikan sudah di interior yang benar.
3. Kalau beat-nya sudah bergerak maju dan tidak bisa dipenuhi, pakai **S7** untuk memulai ulang
   beat tersebut.

---

**S7 — Beat-nya benar-benar rusak: satu objektif tidak bisa diselesaikan**

Mulai ulang beat saat ini. Empat cara, dari termurah ke termahal:

**1. `/restart` (gratis).** Memuat ulang beat ini di sesi yang sama lewat `SceneFlow.begin_chapter`.
Flag cerita, inventory, dan file save tetap; prasyarat beat dipasang ulang otomatis. Pakai ini dulu.

**2. `/next` (gratis).** Kalau objektif yang rusak bisa dilewati tanpa merusak cerita, lompat ke
beat berikutnya. Berhenti sendiri di beat terakhir bab.

**3. Developer jump (butuh `--dev` saat peluncuran).** `Esc` → **Developer jump** → pilih bab, pilih
beat → **Jump**. Fungsinya sama dengan `/restart`, tetapi bisa memilih beat lain.

**4. Chapter Select — mahal, dan hanya kalau memang mau mengulang.**
Menu utama → **Chapter Select** → pilih bab atau beat tertentu.

> **Peringatan: Chapter Select menghapus save.** Ia mereset progres dan menghapus file save sebelum
> mulai. Pemain akan kehilangan posisinya di cerita dan `Continue` akan hilang setelahnya. `/restart`
> dan `/next` **tidak** melakukan ini — itulah sebabnya keduanya disebut lebih dulu.

Id beat-nya, supaya Anda bisa menyebutnya dengan tepat:

| Bab | Beat |
| --- | --- |
| 1 — The Technological Divide | 1.1 Home cutscene · 1.2 Walk to school · 1.3 Geography and announcement · 1.4 Tell the parents · 1.5 The unmarked box · 1.6 Laptop inspection · 1.7 Exam day · 1.8 Results and finale |
| 2 — Words That Spread | 2.1 Opening conflict · 2.2 Whispers and group chat · 2.3 Body under stress · 2.4 Quiet church and dusk · 2.5 Fastest route puzzle · 2.6 Pascal worksheet · 2.7 Evidence and lab check · 2.8 Counselling room · 2.9 Mediation · 2.10 Chapter finale |
| 3 — What We Throw Away | 3.1 Bicycle ride home · 3.2 Swollen battery and TV report · 3.3 Porch timer and desk analysis · 3.4 Post Office ticket · 3.5 Ride to the recycling centre · 3.6 Conveyor, fungi and rebuild · 3.7 Laptop recovery · 3.8 Monday workshop · 3.9 Moral value and credits |

Sebutkan juga kalau perlu: **2.4** adalah adegan hujan dan badai gereja, **3.1** adalah adegan
sepeda, **2.10** dan **3.9** adalah penutup bab.

---

**S8 — Upaya terakhir: reset semuanya antar pengunjung**

Hanya antar pemain, jangan pernah di tengah permainan.

1. `Esc` → **Back to Main Menu**.
2. Menu utama → **New Game**. Ini mereset progres dan menghapus save.
3. Untuk mereset settings juga (audio, fullscreen, kecepatan teks), tutup game lalu hapus
   `%APPDATA%\Godot\app_userdata\story-game\settings.cfg`. Game membuatnya kembali dengan nilai
   default saat dijalankan berikutnya.

Save berada di `%APPDATA%\Godot\app_userdata\story-game\save_game.cfg` — settings di sebelahnya,
`settings.cfg`. Keduanya teks biasa. Anda bisa menyalinnya ke tempat lain sebelum acara dan
mengembalikannya setelahnya; itu cara tercepat mendapatkan kembali keadaan yang sudah terbukti baik.

---

### 2.4 Menyerahkan keyboard kembali

Sebelum pemain menyentuh apa pun lagi:

1. `/speed` tanpa angka, lalu kembalikan kalau tidak 4.1 m/s: `/speed 4.1`.
2. Kalau pernah memakai `/perf low`: `/perf high`.
3. `/recover` — atau cukup tutup overlay, yang mereset freecam/fly/noclip dan `camera_unlock`.
4. Tekan `F1` + `F2` + `F3` untuk menutup overlay.
5. Pastikan kursor terlihat dan kamera berada di belakang Indah.

---

## Kartu satu halaman

Cetak ini. Sisa dokumen ini hanya penjelasan.

```
SEBELUM ACARA
  jalankan:  godot --path . -- --dev
  periksa:   F1+F2+F3 membuka panel | FPS hijau >55 | audio | kursor terlihat | /speed = 4.1
  lalu:      F1+F2+F3 untuk menutup

OVERLAY
  F1+F2+F3        buka / tutup (ketiganya dalam 1 dtk)
  F4              ciutkan panel
  /               konsol      Esc menutup konsol
  menutup overlay mereset mode kamera/gerak (tapi BUKAN /speed dan /perf)

PERINTAH
  /recover                reset kontrol, kamera, pause, dialog, kursor, cutscene, mode debug
  /unstuck                kembali ke posisi berdiri terakhir yang aman
  /restart                muat ulang BEAT ini (flag + save tetap)
  /next                   lompat ke beat berikutnya
  /perf low|high          darurat FPS / kembalikan
  /fullscreen             windowed <-> fullscreen
  /noclip true|false      terbang menembus segalanya
  /fly true|false         terbang, tabrakan tetap aktif
  /freecam true|false     lepas kamera
  /camera_unlock true|false   orbit + zoom
  /speed 1-200            kecepatan (LENGKET - kembalikan ke 4.1!)
  /help   /clear

MACET?  termurah dulu
  nyangkut di dinding .. /unstuck -> /recover -> /noclip true -> keluar -> /noclip false
  kamera salah ......... /recover -> /camera_unlock true lalu false -> Esc/Resume -> /restart
  tidak bisa gerak ..... /recover
  minigame macet ....... Esc  (diam-diam melewati kartunya)
  cutscene macet ....... tunggu 15 dtk -> F1+F2+F3 -> /recover -> kalau perlu /restart
  beat rusak ........... /restart -> /next -> Esc -> Developer jump
  hapus semua .......... menu utama -> Chapter Select   (MENGHAPUS SAVE)

SERAHKAN KEMBALI
  /speed 4.1 -> /perf high (kalau dipakai) -> /recover -> tutup overlay

JANGAN
  Esc saat kartu minigame terbuka (tidak sengaja melewatinya)
  lupa mengembalikan /speed sebelum menyerahkan keyboard
  Chapter Select di tengah permainan kecuali memang mau mengulang
  janjikan tombol cuaca - R dan T tidak melakukan apa pun
  janjikan --rain / --dusk / --night - sejak v10 flag itu tidak berfungsi
```

---

## Referensi

| Item | Nilai |
| --- | --- |
| Jendela default | 1440 × 810, Windowed (stretch mode `canvas_items`, aspect `expand`) |
| Renderer | Direct3D 12 di Windows, MSAA 2× |
| Fisika | Jolt |
| Save | `%APPDATA%\Godot\app_userdata\story-game\save_game.cfg` |
| Settings | `%APPDATA%\Godot\app_userdata\story-game\settings.cfg` |
| Titik autosave | Awal setiap beat, akhir setiap bab, setelah ending |
| Kecepatan bawaan | Jalan 4.1 m/s · lari 6.2 m/s (`/speed 4.1` mengembalikannya) |
| Aplikasi pendamping | `LazarusProgram\RUANG10Guide.exe`, dijalankan sekali saat boot, ditutup saat keluar |
| Flag panggung saat peluncuran | `--dev` — satu-satunya flag operator. Diletakkan setelah `--`: `godot --path . -- --dev`. |
| Flag mati | `--rain`, `--dusk`, `--night` (dibaca `scripts/world.gd`, yang sudah tidak dipakai scene mana pun) |
| Ambang kesehatan | FPS: hijau >55, kuning 30–55, merah <30 · Draw calls: merah di atas 350 |

Alat uji (untuk persiapan sebelum acara, bukan untuk dipakai saat pengunjung ada):

| Alat | Fungsinya |
| --- | --- |
| `--layout-check` | Membangun dunia lalu keluar. Mencetak `LAYOUT OK` kalau layout dan anchor ruangan benar. |
| `scenes/debug/debug_overlay_selftest.tscn` | Menguji overlay, konsol, dan semua perintah tanpa GPU. Mencetak `DEBUGTEST PASS (51 checks)`. |
| `-- --view=<nama> --moment=<id> --shot=<path>` | Memotret satu sudut dunia dalam satu moment cuaca. Contoh: `-- --view=school_yard --moment=ch2_storm --shot=badai.png`. Nama moment: `ch1_morning`, `ch2_rain`, `ch2_storm`, `ch2_sunset`, `ch3_night`, dan sejenisnya; alias `day`, `dusk`, `night`, `rain` juga diterima. |
| `-- --strike=<0-1>` | Menambahkan satu kilat ke potret di atas, untuk memeriksa kilat dan guruh. |

Baris log yang berguna, kalau Anda sedang membaca konsol:

```
LAZARUS companion started pid=...      pendamping berjalan
LAZARUS companion not found at ...     pendamping tidak ada, game tetap normal
CH1 BEAT 1.3                           beat dimulai
SCENEFLOW CHAPTER FINISHED 2           bab selesai, bab berikutnya dimuat
SCENEFLOW ENDING DONE                  kredit selesai
DEV JUMP chapter=2 beat=2.5            developer jump dijalankan
MENU REPLAY chapter 3 beat 3.1         lompatan Chapter Select dijalankan
Scene changed: debug movement modes returned to normal.   mode debug direset oleh pergantian scene
```

# Tugas Algoritma AI — Logistic Regression & K-Means Clustering

Repository ini berisi implementasi dua algoritma dasar kecerdasan buatan menggunakan **R**:

1. **Regresi Logistik** — memprediksi probabilitas kelulusan mahasiswa.
2. **K-Means Clustering** — mengelompokkan mahasiswa berdasarkan pola belajar.

Analisis dilakukan secara **manual** (rumus dihitung langkah demi langkah) sekaligus dibandingkan dengan fungsi bawaan R (`glm()` dan `kmeans()`).

---

## Struktur Repository

| File | Deskripsi |
|------|-----------|
| `script.R` | Seluruh alur analisis: regresi logistik, K-Means, evaluasi, dan visualisasi. |
| `dataset_A_logistic.csv` | Data untuk regresi logistik (8 mahasiswa). |
| `dataset_B_kmeans-2.csv` | Data untuk K-Means clustering (6 mahasiswa). |
| `grafik_logistic.png` | Output grafik probabilitas (dihasilkan saat script dijalankan). |
| `grafik_kmeans.png` | Output scatter plot hasil clustering (dihasilkan saat script dijalankan). |

---

## Dataset

### A. `dataset_A_logistic.csv` — Regresi Logistik

| Kolom | Keterangan |
|-------|------------|
| `Mahasiswa` | ID mahasiswa (M1–M8) |
| `X1` | Jam belajar per minggu |
| `X2` | Kehadiran / jam praktikum |
| `Y` | Label aktual: `1` = lulus, `0` = tidak lulus |

```csv
Mahasiswa,X1,X2,Y
M1,20,60,0
M2,30,70,0
M3,40,70,1
M4,50,80,1
M5,25,90,0
M6,15,50,0
M7,35,60,0
M8,45,50,1
```

### B. `dataset_B_kmeans-2.csv` — K-Means Clustering

| Kolom | Keterangan |
|-------|------------|
| `Mahasiswa` | ID mahasiswa (A–F) |
| `X1` | Jam belajar per minggu |
| `X2` | Jam praktikum per minggu |

```csv
Mahasiswa,X1,X2
A,2,1
B,2,2
C,3,1
D,7,7
E,7,8
F,8,7
```

---

## Alur Analisis (`script.R`)

### Pembacaan Dataset
Fungsi `baca_dataset()` mencari file CSV secara otomatis berdasarkan pola nama. Jika file tidak ditemukan, pengguna diminta memilih file secara manual melalui `file.choose()`.

### TASK 1 — Regresi Logistik

Model yang digunakan:

```
z  = -6 + 0.1·X1 + 0.05·X2
p  = 1 / (1 + e^(-z))        # fungsi sigmoid
```

| Langkah | Penjelasan |
|---------|------------|
| Hitung `z` dan `p` | Menghitung skor linear dan probabilitas lulus tiap mahasiswa. |
| Klasifikasi | `p >= 0.5` → kelas 1, dan `p >= 0.7` → kelas 1 (dua threshold dibandingkan). |
| Confusion matrix & accuracy | Evaluasi prediksi terhadap label aktual `Y` pada threshold 0,5 dan 0,7. |
| Perbandingan manual vs R | Mencocokkan probabilitas hasil hitung manual dengan hasil R (toleransi 4 desimal). |
| Pembanding `glm()` | Model regresi logistik bawaan R sebagai pembanding (koefisien tidak stabil karena data terpisah sempurna / *perfect separation*). |
| Visualisasi | Grafik batang probabilitas per mahasiswa dengan garis threshold 0,5 dan 0,7. |

### TASK 2 — K-Means Clustering

Centroid awal:

```
C1 = (2, 1)
C2 = (7, 7)
```

| Langkah | Penjelasan |
|---------|------------|
| Jarak Euclidean | Menghitung jarak tiap titik ke setiap centroid. |
| Iterasi manual | Menugaskan titik ke centroid terdekat, lalu memperbarui centroid = rata-rata anggota cluster. |
| Iterasi 1 & 2 | Menampilkan proses iterasi dan mengecek apakah ada mahasiswa yang berpindah cluster. |
| Pembanding `kmeans()` | Membandingkan hasil manual dengan `kmeans()` bawaan R (algoritma Lloyd). |
| Karakteristik cluster | Menghitung rata-rata `X1` dan `X2` untuk setiap cluster. |

### TASK 4 — Eksperimen Perubahan Centroid Awal

Kondisi awal `C2 = (7,7)` diubah menjadi `C2 = (3,1)` untuk mengamati pengaruh **inisialisasi centroid** terhadap hasil akhir clustering (anggota cluster dan jumlah iterasi).

---

## Cara Menjalankan

### Prasyarat
- **R** versi 3.x atau lebih baru (https://cran.r-project.org/).
- Tidak membutuhkan package tambahan — seluruh fungsi menggunakan R base.

### Langkah

1. Buka R / RStudio.
2. Set working directory ke folder proyek:

```r
setwd("E:/Tugas Algo AI")
```

3. Jalankan seluruh script:

```r
source("script.R")
```

Atau jalankan langsung dari terminal:

```bash
Rscript script.R
```

> **Catatan:** Letakkan `script.R` di folder yang sama dengan kedua file CSV. Jika tidak ditemukan, script akan meminta pemilihan file secara manual melalui dialog.

---

## Output yang Dihasilkan

- **Konsol:** tabel probabilitas, confusion matrix, accuracy, hasil iterasi K-Means, rata-rata cluster, dan perbandingan kondisi awal vs setelah perubahan centroid.
- **`grafik_logistic.png`** — bar chart probabilitas kelulusan dengan garis threshold.
- **`grafik_kmeans.png`** — scatter plot sebaran cluster beserta centroid.

---

## Ringkasan Teknis

| Aspek | Detail |
|-------|--------|
| Bahasa | R (base, tanpa dependency eksternal) |
| Algoritma | Regresi Logistik (sigmoid), K-Means (Lloyd) |
| Metrik evaluasi | Confusion matrix, accuracy |
| Metrik clustering | Jarak Euclidean, Within-cluster Sum of Squares (WCSS) |
| Visualisasi | `barplot` dan `plot` bawaan R, disimpan sebagai PNG |

---

## Lisensi

Proyek ini dibuat untuk keperluan tugas akademik (Tugas Algoritma AI).

# --- Membaca dataset (otomatis mencari nama file yang cocok) ---------
baca_dataset <- function(pola, keterangan) {
  cocok <- list.files(pattern = pola, ignore.case = TRUE)
  if (length(cocok) >= 1) {
    cat("Membaca", keterangan, "dari:", cocok[1], "\n")
    return(read.csv(cocok[1]))
  }
  cat("File", keterangan, "tidak ditemukan di", getwd(),
      "\nSilakan pilih file secara manual...\n")
  read.csv(file.choose())
}

data_a <- baca_dataset("^dataset_A_logistic.*\\.csv$", "dataset A")
data_b <- baca_dataset("^dataset_B_kmeans.*\\.csv$",   "dataset B")

str(data_a)
str(data_b)

# =====================================================================
# TASK 1 - LOGISTIC REGRESSION
# =====================================================================

# --- No. 2: nilai z dan probabilitas --------------------------------
# Model dari soal: z = -6 + 0,1*X1 + 0,05*X2
b0 <- -6
b1 <- 0.1
b2 <- 0.05

data_a$z    <- b0 + b1 * data_a$X1 + b2 * data_a$X2
data_a$prob <- 1 / (1 + exp(-data_a$z))      # fungsi sigmoid, setara plogis(z)

# --- No. 3 dan 5: prediksi kelas pada dua threshold ------------------
klasifikasi <- function(prob, threshold) ifelse(prob >= threshold, 1, 0)

data_a$pred_05 <- klasifikasi(data_a$prob, 0.5)
data_a$pred_07 <- klasifikasi(data_a$prob, 0.7)

cat("\n=== Tabel hasil Logistic Regression ===\n")
print(transform(data_a, prob = round(prob, 4)))

# --- No. 4: confusion matrix dan accuracy ----------------------------
evaluasi <- function(aktual, prediksi) {
  cm <- table(Aktual   = factor(aktual,   levels = c(0, 1)),
              Prediksi = factor(prediksi, levels = c(0, 1)))
  list(confusion_matrix = cm,
       accuracy = sum(diag(cm)) / sum(cm))
}

eval_05 <- evaluasi(data_a$Y, data_a$pred_05)
eval_07 <- evaluasi(data_a$Y, data_a$pred_07)

cat("\n=== Threshold 0,5 ===\n"); print(eval_05)
cat("\n=== Threshold 0,7 ===\n"); print(eval_07)

berubah <- data_a$Mahasiswa[data_a$pred_05 != data_a$pred_07]
cat("\nPrediksi berubah (0,5 -> 0,7):",
    if (length(berubah)) paste(berubah, collapse = ", ") else "tidak ada", "\n")

# --- No. 6: perbandingan dengan hitungan manual ----------------------
prob_manual <- c(0.2689, 0.6225, 0.8176, 0.9526, 0.7311, 0.1192, 0.6225, 0.7311)

if (length(prob_manual) == nrow(data_a)) {
  banding_lr <- data.frame(Mahasiswa = data_a$Mahasiswa,
                           Manual    = prob_manual,
                           R         = round(data_a$prob, 4))
  banding_lr$Selisih <- abs(banding_lr$Manual - banding_lr$R)
  cat("\n=== Probabilitas: manual vs R ===\n")
  print(banding_lr)
  cat("Semua sama (4 desimal)?", all(banding_lr$Selisih < 1e-4), "\n")
} else {
  cat("\nJumlah nilai manual tidak sama dengan jumlah baris dataset A.\n")
}

gambar_probabilitas <- function() {
  warna <- ifelse(data_a$Y == 1, "#0072B2", "#D55E00")
  posisi <- barplot(data_a$prob, names.arg = data_a$Mahasiswa, col = warna,
                    border = NA, ylim = c(0, 1.1),
                    ylab = "P(Y = 1 | X)",
                    main = "Probabilitas menyelesaikan program")
  text(posisi, data_a$prob + 0.04, labels = round(data_a$prob, 3), cex = 0.8)
  abline(h = 0.5, lty = 2)
  abline(h = 0.7, lty = 3)
  legend("topleft", bty = "n", cex = 0.8,
         legend = c("Aktual Y = 1", "Aktual Y = 0",
                    "Threshold 0,5", "Threshold 0,7"),
         fill = c("#0072B2", "#D55E00", NA, NA), border = NA,
         lty = c(NA, NA, 2, 3))
}
gambar_probabilitas()
png("grafik_logistic.png", width = 1600, height = 900, res = 200)
gambar_probabilitas()
dev.off()

# Catatan: koefisien soal sudah ditentukan. glm() hanya sebagai pembanding;
# data terpisah sempurna sehingga koefisien glm tidak stabil.
model_glm <- suppressWarnings(
  glm(Y ~ X1 + X2, data = data_a, family = binomial)
)
cat("\nKoefisien glm (hanya pembanding, tidak dipakai dalam analisis):\n")
print(coef(model_glm))

# =====================================================================
# TASK 2 - K-MEANS CLUSTERING
# =====================================================================

X <- as.matrix(data_b[, c("X1", "X2")])
rownames(X) <- data_b$Mahasiswa

centroid_awal <- rbind(C1 = c(2, 1), C2 = c(7, 7))
colnames(centroid_awal) <- c("X1", "X2")

jarak_euclid <- function(X, centroid) {
  t(apply(X, 1, function(p) sqrt(colSums((t(centroid) - p)^2))))
}

# Jika jarak sama, which.min memilih cluster dengan nomor terkecil.
satu_iterasi <- function(X, centroid) {
  d  <- jarak_euclid(X, centroid)
  cl <- apply(d, 1, which.min)
  baru <- t(sapply(seq_len(nrow(centroid)), function(k) {
    if (any(cl == k)) colMeans(X[cl == k, , drop = FALSE])
    else centroid[k, ]                 # cluster kosong: centroid tetap
  }))
  dimnames(baru) <- dimnames(centroid)
  list(jarak = round(d, 3), cluster = cl, centroid_baru = round(baru, 3))
}

# --- No. 8 dan 9: iterasi pertama ------------------------------------
iter1 <- satu_iterasi(X, centroid_awal)
cat("\n=== K-Means manual: iterasi 1 ===\n"); print(iter1)

# --- No. 10: iterasi kedua -------------------------------------------
iter2 <- satu_iterasi(X, iter1$centroid_baru)
cat("\n=== K-Means manual: iterasi 2 ===\n"); print(iter2)
cat("Ada mahasiswa yang berpindah cluster?",
    !identical(iter1$cluster, iter2$cluster), "\n")

# --- No. 11: fungsi kmeans() bawaan R --------------------------------
km <- kmeans(X, centers = centroid_awal, algorithm = "Lloyd", iter.max = 10)

cat("\n=== Hasil kmeans() ===\n")
print(km$cluster)
print(round(km$centers, 3))
cat("Within-cluster sum of squares:", round(km$withinss, 3),
    "| total:", round(km$tot.withinss, 3), "\n")

gambar_cluster <- function(hasil, judul) {
  warna  <- c("#0072B2", "#D55E00")
  simbol <- c(16, 17)
  plot(X, col = warna[hasil$cluster], pch = simbol[hasil$cluster], cex = 1.6,
       xlim = c(0, 10), ylim = c(0, 10),
       xlab = "Jam belajar per minggu (X1)",
       ylab = "Jam praktikum per minggu (X2)", main = judul)
  grid()
  text(X, labels = rownames(X), pos = 4, cex = 0.9)
  points(hasil$centers, pch = 8, cex = 2, lwd = 2)
  legend("topleft", bty = "n", pch = c(simbol, 8), col = c(warna, "black"),
         legend = c("Cluster 1", "Cluster 2", "Centroid"))
}
gambar_cluster(km, "Hasil K-Means (K = 2)")
png("grafik_kmeans.png", width = 1400, height = 1100, res = 200)
gambar_cluster(km, "Hasil K-Means (K = 2)")
dev.off()

# --- No. 12: karakteristik tiap cluster ------------------------------
cat("\n=== Rata-rata tiap cluster ===\n")
print(aggregate(cbind(X1, X2) ~ Cluster,
                data = data.frame(X, Cluster = km$cluster), FUN = mean))

# =====================================================================
# TASK 4 - EKSPERIMEN: MENGUBAH CENTROID AWAL C2
# =====================================================================
# Kondisi awal   : C1 = (2,1), C2 = (7,7)
# Setelah diubah : C1 = (2,1), C2 = (3,1)

centroid_uji <- rbind(C1 = c(2, 1), C2 = c(3, 1))
colnames(centroid_uji) <- c("X1", "X2")

cat("\n=== Eksperimen: iterasi manual dengan C2 = (3,1) ===\n")
cen <- centroid_uji
cluster_lama <- NULL
for (i in 1:10) {
  langkah <- satu_iterasi(X, cen)
  cat("\nIterasi", i, "\n")
  print(cbind(langkah$jarak, Cluster = langkah$cluster))
  cat("Centroid baru:\n"); print(langkah$centroid_baru)
  if (identical(langkah$cluster, cluster_lama)) {
    cat("-> Anggota cluster tidak berubah lagi, iterasi dihentikan.\n")
    break
  }
  cluster_lama <- langkah$cluster
  cen <- langkah$centroid_baru
}

km_uji <- tryCatch(
  kmeans(X, centers = centroid_uji, algorithm = "Lloyd", iter.max = 10),
  error = function(e) {
    cat("\nkmeans() gagal:", conditionMessage(e), "\n")
    NULL
  }
)

if (!is.null(km_uji)) {
  cat("\n=== Perbandingan kondisi awal dan setelah perubahan ===\n")
  print(data.frame(Mahasiswa      = rownames(X),
                   Cluster_awal   = km$cluster,
                   Cluster_diubah = km_uji$cluster))
  cat("Anggota cluster akhir sama?",
      all(km$cluster == km_uji$cluster), "\n")
  cat("Jumlah iterasi kmeans(): awal =", km$iter,
      "| diubah =", km_uji$iter, "\n")
  gambar_cluster(km_uji, "K-Means dengan C2 awal = (3,1)")
}
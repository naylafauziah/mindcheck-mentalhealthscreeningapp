import 'package:flutter/material.dart';

import 'app_colors.dart';

// Tiga level ini digunakan untuk interpretasi tampilan dan arahan tindak lanjut. Klasifikasi utama SRQ-20 tetap mengikuti nilai pisah 5/6.
String getDisplayStatus(int score) {
  if (score <= 5) return 'Baik-baik saja';
  if (score <= 12) return 'Perlu perhatian';
  return 'Disarankan mencari bantuan profesional';
}

String getDisplayMessage(int score) {
  if (score <= 5) {
    return 'Hasil skrining menunjukkan kondisi kamu masih dalam kategori baik. Tetap jaga kesehatan mentalmu ya.';
  }
  if (score <= 12) {
    return 'Hasil skrining menunjukkan kamu mulai perlu memberi perhatian lebih pada kondisi dirimu. Coba luangkan waktu untuk beristirahat dan merawat diri.';
  }
  return 'Hasil skrining menunjukkan bahwa kamu mungkin membutuhkan dukungan lebih lanjut.';
}

Color getDisplayColor(int score) {
  if (score <= 5) return AppColors.success;
  if (score <= 12) return AppColors.warning;
  return AppColors.danger;
}

Color getDisplayBackgroundColor(int score) {
  if (score <= 5) return AppColors.successSoft;
  if (score <= 12) return AppColors.warningSoft;
  return AppColors.dangerSoft;
}

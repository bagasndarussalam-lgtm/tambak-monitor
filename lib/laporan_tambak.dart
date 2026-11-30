import 'jenis_ukur.dart';
import 'kondisi_petak.dart';
import 'petak_tambak.dart';
import 'statistik_bacaan.dart';

/// Menyusun laporan dari kumpulan petak tambak.
class LaporanTambak {
  /// Mengembalikan petak yang tidak aman, terurut dari kondisi terburuk.
  List<PetakTambak> perluPerhatian(Iterable<PetakTambak> petak) {
    return petak.where((p) => p.kondisi != KondisiPetak.aman).toList()..sort();
  }

  /// Mengembalikan jumlah petak untuk setiap kondisi.
  Map<KondisiPetak, int> hitungPerKondisi(Iterable<PetakTambak> petak) {
    return petak.fold<Map<KondisiPetak, int>>(
      {for (final kondisi in KondisiPetak.values) kondisi: 0},
      (hasil, p) {
        hasil[p.kondisi] = hasil[p.kondisi]! + 1;
        return hasil;
      },
    );
  }

  /// Mengembalikan ringkasan jumlah per kondisi dalam satu baris.
  String ringkasan(Iterable<PetakTambak> petak) {
    return hitungPerKondisi(petak).entries
        .map((e) => '${e.key.label}: ${e.value}')
        .join(', ');
  }

  /// Mengembalikan statistik bacaan per jenis ukur untuk [petak].
  Map<JenisUkur, StatistikBacaan> statistik(PetakTambak petak) {
    final hasil = <JenisUkur, StatistikBacaan>{};
    for (final jenis in petak.riwayatBacaan.map((b) => b.jenis).toSet()) {
      final nilai = petak.riwayatBacaan
          .where((b) => b.jenis == jenis)
          .map((b) => b.nilai)
          .toList();
      hasil[jenis] = StatistikBacaan.dari(nilai);
    }
    return hasil;
  }
}

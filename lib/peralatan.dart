import 'beridentitas.dart';
import 'pencatat_riwayat.dart';

/// Dasar semua peralatan penanganan air di petak tambak.
abstract class Peralatan with PencatatRiwayat implements Beridentitas {
  /// Kode unik peralatan.
  @override
  final String id;

  /// Nama peralatan.
  final String nama;

  bool _aktif = false;

  /// Membuat peralatan dengan [id] dan [nama].
  Peralatan(this.id, this.nama);

  /// Penjelasan singkat fungsi peralatan.
  String get fungsi;

  /// Bernilai true jika peralatan sedang menyala.
  bool get aktif => _aktif;

  /// Menyalakan peralatan dan mencatatnya ke riwayat.
  void nyalakan() {
    if (_aktif) return;
    _aktif = true;
    catat('$nama $id dinyalakan');
  }

  /// Mematikan peralatan dan mencatatnya ke riwayat.
  void matikan() {
    if (!_aktif) return;
    _aktif = false;
    catat('$nama $id dimatikan');
  }
}

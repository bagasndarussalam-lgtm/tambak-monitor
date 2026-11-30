/// Induk semua kegagalan yang berasal dari aturan domain tambak.
class TambakException implements Exception {
  /// Pesan kegagalan yang bisa dibaca manusia.
  final String pesan;

  /// Membuat exception dengan [pesan].
  const TambakException(this.pesan);

  @override
  String toString() => '$runtimeType: $pesan';
}

/// Bacaan alat ukur ditolak karena di luar rentang fisik yang masuk akal.
class BacaanDitolakException extends TambakException {
  /// Id alat yang menghasilkan bacaan.
  final String idAlat;

  /// Nilai bacaan yang ditolak.
  final double nilai;

  /// Membuat exception untuk bacaan [nilai] dari alat [idAlat].
  const BacaanDitolakException(this.idAlat, this.nilai, super.pesan);
}

/// Alat ukur gagal merespons.
class AlatTidakMeresponsException extends TambakException {
  /// Id alat yang gagal merespons.
  final String idAlat;

  /// Membuat exception untuk alat [idAlat].
  const AlatTidakMeresponsException(this.idAlat, super.pesan);
}

/// Sebuah aturan bisnis tambak dilanggar.
class AturanBisnisException extends TambakException {
  /// Id petak tempat pelanggaran terjadi.
  final String idPetak;

  /// Membuat exception untuk petak [idPetak].
  const AturanBisnisException(this.idPetak, super.pesan);
}

/// Data dengan ID tertentu tidak ditemukan.
class DataTidakDitemukanException extends TambakException {
  /// ID yang dicari.
  final String id;

  /// Membuat exception untuk ID [id].
  const DataTidakDitemukanException(this.id, super.pesan);
}

/// ID yang sama sudah terdaftar.
class IdGandaException extends TambakException {
  /// ID yang bentrok.
  final String id;

  /// Membuat exception untuk ID [id].
  const IdGandaException(this.id, super.pesan);
}

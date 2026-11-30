import 'beridentitas.dart';
import 'tambak_exception.dart';

/// Penyimpanan objek ber-ID dengan pencarian cepat lewat [Map].
class Registri<T extends Beridentitas> {
  final Map<String, T> _data = {};

  /// Menambahkan [item] ke registri.
  ///
  /// Melempar [IdGandaException] jika ID sudah terdaftar.
  void tambah(T item) {
    if (_data.containsKey(item.id)) {
      throw IdGandaException(item.id, 'ID ${item.id} sudah terdaftar.');
    }
    _data[item.id] = item;
  }

  /// Mengembalikan item ber-[id], atau null jika tidak ada.
  T? cari(String id) => _data[id];

  /// Mengembalikan item ber-[id].
  ///
  /// Melempar [DataTidakDitemukanException] jika tidak ada.
  T ambil(String id) {
    final item = _data[id];
    if (item == null) {
      throw DataTidakDitemukanException(
        id,
        'Data dengan ID $id tidak ditemukan.',
      );
    }
    return item;
  }

  /// Seluruh item sesuai urutan penambahan.
  List<T> get semua => List.unmodifiable(_data.values);

  /// Item yang memenuhi [syarat].
  List<T> saring(bool Function(T item) syarat) =>
      _data.values.where(syarat).toList();

  /// Hasil [ubah] untuk setiap item.
  List<R> petakan<R>(R Function(T item) ubah) =>
      _data.values.map(ubah).toList();
}

import 'bisa_otomatis.dart';
import 'peralatan.dart';

/// Peralatan penambah oksigen terlarut.
class Aerator extends Peralatan implements BisaOtomatis {
  /// Membuat aerator dengan [id].
  Aerator(String id) : super(id, 'Aerator');

  @override
  String get fungsi => 'Menambah oksigen terlarut';

  @override
  void nyalakanOtomatis(String alasan) {
    catat('Otomatis: $alasan');
    nyalakan();
  }
}

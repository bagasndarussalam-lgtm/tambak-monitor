import 'bacaan.dart';
import 'jenis_ukur.dart';
import 'komoditas.dart';

void main() {
  const udang = Komoditas.udang();
  final bacaan = Bacaan('OKS-1', JenisUkur.oksigen, 3.2);
  print('${udang.nama} butuh oksigen minimal ${udang.oksigenMin}');
  print('Bacaan: $bacaan');
}

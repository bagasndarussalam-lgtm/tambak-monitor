import 'dart:io';

import 'package:tambak_monitor/aerator.dart';
import 'package:tambak_monitor/alat_ukur.dart';
import 'package:tambak_monitor/bacaan.dart';
import 'package:tambak_monitor/bisa_dikalibrasi.dart';
import 'package:tambak_monitor/bisa_otomatis.dart';
import 'package:tambak_monitor/jenis_ukur.dart';
import 'package:tambak_monitor/komoditas.dart';
import 'package:tambak_monitor/kondisi_petak.dart';
import 'package:tambak_monitor/laporan_tambak.dart';
import 'package:tambak_monitor/pembaca_petak.dart';
import 'package:tambak_monitor/pemberi_peringatan.dart';
import 'package:tambak_monitor/peralatan.dart';
import 'package:tambak_monitor/petak_tambak.dart';
import 'package:tambak_monitor/pompa.dart';
import 'package:tambak_monitor/registri.dart';
import 'package:tambak_monitor/sensor_oksigen.dart';
import 'package:tambak_monitor/sensor_ph.dart';
import 'package:tambak_monitor/sensor_suhu.dart';
import 'package:tambak_monitor/statistik_bacaan.dart';
import 'package:tambak_monitor/tambak_exception.dart';

int _lulus = 0;
int _gagal = 0;

/// Mencetak hasil satu pemeriksaan dan menghitung yang lulus atau gagal.
void periksa(bool kondisi, String nama) {
  if (kondisi) {
    _lulus++;
  } else {
    _gagal++;
  }
  print('${kondisi ? 'LULUS' : 'GAGAL'} — $nama');
}

/// Mengembalikan true jika [aksi] melempar objek bertipe [T].
Future<bool> melempar<T extends Object>(Future<void> Function() aksi) async {
  try {
    await aksi();
  } on T {
    return true;
  } on Object {
    return false;
  }
  return false;
}

PetakTambak _petak(String id, {Aerator? aerator, PemberiPeringatan? pemberi}) {
  final petak = PetakTambak(
    id,
    const Komoditas.udang(),
    pemberi: pemberi ?? PeringatanPerekam(),
  );
  if (aerator != null) {
    petak.tambahPeralatan(aerator);
  }
  return petak;
}

/// Menjalankan seluruh pemeriksaan project pemantauan tambak.
Future<void> main() async {
  print('=== Komoditas dan constructor ===');
  periksa(
    const Komoditas.udang().oksigenMin == 4,
    'Komoditas.udang() memakai ambang oksigen 4',
  );
  periksa(
    const Komoditas.bandeng().suhuMin == 25,
    'Komoditas.bandeng() memakai suhu minimum bawaan 25',
  );

  print('=== Alat ukur ===');
  final suhu = await SensorSuhu('SUH-1').baca();
  periksa(
    suhu.nilai == 29.0 && suhu.jenis == JenisUkur.suhu,
    'SensorSuhu mengembalikan bacaan suhu 29.0',
  );
  final semuaAlat = <AlatUkur>[
    SensorSuhu('S1'),
    SensorPh('P1'),
    SensorOksigen('O1'),
  ];
  final semuaBacaan = await Future.wait(semuaAlat.map((a) => a.baca()));
  periksa(
    semuaBacaan.map((b) => b.jenis).toSet().length == 3,
    'List<AlatUkur> diproses polimorfis menjadi tiga jenis bacaan',
  );
  periksa(
    await melempar<BacaanDitolakException>(
      () => SensorPh('PH-X', nilaiSimulasi: -3).baca(),
    ),
    '[gagal] pH negatif ditolak BacaanDitolakException',
  );
  periksa(
    await melempar<BacaanDitolakException>(
      () => SensorOksigen('OKS-X', nilaiSimulasi: 25).baca(),
    ),
    '[gagal] oksigen di atas batas fisik ditolak',
  );
  final mati = SensorOksigen('OKS-M')..matikan();
  var semuaMelempar = true;
  for (var i = 0; i < 3; i++) {
    if (!await melempar<AlatTidakMeresponsException>(() => mati.baca())) {
      semuaMelempar = false;
    }
  }
  periksa(
    semuaMelempar && mati.gagalBeruntun == 3 && mati.bermasalah,
    '[gagal] alat tidak merespons 3 kali berturut-turut ditandai bermasalah',
  );
  mati.hidupkan();
  periksa(
    mati.gagalBeruntun == 0 && !mati.bermasalah,
    'hidupkan() mereset catatan kegagalan',
  );

  print('=== Petak dan aturan bisnis ===');
  final aeratorB = Aerator('AER-B');
  final pBahaya = _petak('P-B', aerator: aeratorB);
  pBahaya.terimaBacaan(Bacaan('OKS-1', JenisUkur.oksigen, 3.2));
  periksa(
    aeratorB.aktif,
    'aturan wajib: oksigen di bawah ambang menyalakan aerator',
  );
  periksa(
    pBahaya.kondisi == KondisiPetak.bahaya,
    'oksigen di bawah ambang membuat kondisi bahaya',
  );
  final pWaspada = _petak('P-W', aerator: Aerator('AER-W'));
  pWaspada.terimaBacaan(Bacaan('OKS-2', JenisUkur.oksigen, 4.5));
  periksa(
    pWaspada.kondisi == KondisiPetak.waspada,
    'oksigen mendekati ambang membuat kondisi waspada',
  );
  final pAman = _petak('P-A', aerator: Aerator('AER-A'));
  pAman.terimaBacaan(Bacaan('OKS-3', JenisUkur.oksigen, 6.0));
  periksa(
    pAman.kondisi == KondisiPetak.aman,
    'oksigen jauh di atas ambang membuat kondisi aman',
  );
  final tanpaAerator = _petak('P-T');
  periksa(
    await melempar<AturanBisnisException>(
      () async =>
          tanpaAerator.terimaBacaan(Bacaan('OKS-4', JenisUkur.oksigen, 3.0)),
    ),
    '[gagal] oksigen rendah di petak tanpa aerator melanggar aturan wajib',
  );
  periksa(
    await melempar<AturanBisnisException>(() async => pBahaya.tebarBenih(100)),
    '[gagal] aturan karangan 1: benih ditolak saat petak bahaya',
  );
  periksa(
    await melempar<AturanBisnisException>(
      () async => pBahaya.matikanPeralatan(aeratorB),
    ),
    '[gagal] aturan karangan 3: aerator tidak boleh dimatikan saat bahaya',
  );
  final pSensor = _petak('P-S')..tambahAlat(SensorOksigen('A1'));
  periksa(
    await melempar<AturanBisnisException>(
      () async => pSensor.tambahAlat(SensorOksigen('A2')),
    ),
    '[gagal] aturan karangan 2: satu sensor per jenis dalam satu petak',
  );
  periksa(
    await melempar<ArgumentError>(() async => pSensor.luasM2 = -5),
    '[gagal] luas negatif memicu ArgumentError (Error, bukan Exception)',
  );
  final pLuas = PetakTambak(
    'P-L',
    const Komoditas.udang(),
    pemberi: PeringatanPerekam(),
    luasM2: 200,
  )..tebarBenih(5000);
  periksa(
    pLuas.jumlahBenih == 5000 && pLuas.kepadatan == 25.0,
    'tebarBenih menambah jumlah benih dan kepadatan terhitung 25.0',
  );

  print('=== Koleksi, generic, dan urutan ===');
  final urut = [pAman, pBahaya, pWaspada]..sort();
  periksa(
    urut.first == pBahaya && urut.last == pAman,
    'urutan alami Comparable: kondisi terburuk lebih dulu',
  );
  final laporan = LaporanTambak();
  final perlu = laporan.perluPerhatian([pAman, pWaspada, pBahaya]);
  periksa(
    perlu.length == 2 && perlu.first == pBahaya,
    'laporan perluPerhatian memuat dua petak, terburuk di awal',
  );
  periksa(
    laporan.ringkasan([pAman, pWaspada, pBahaya]) ==
        'Aman: 1, Waspada: 1, Bahaya: 1',
    'ringkasan menghitung jumlah petak per kondisi',
  );
  final registri = Registri<PetakTambak>()
    ..tambah(pAman)
    ..tambah(pBahaya);
  periksa(
    registri.cari('P-A') == pAman && registri.cari('P-9') == null,
    'Registri.cari lewat Map mengembalikan objek atau null',
  );
  periksa(
    await melempar<DataTidakDitemukanException>(
      () async => registri.ambil('P-9'),
    ),
    '[gagal] Registri.ambil ID tidak ada melempar DataTidakDitemukan',
  );
  periksa(
    await melempar<IdGandaException>(() async => registri.tambah(pAman)),
    '[gagal] Registri.tambah ID sama melempar IdGandaException',
  );
  final statistik = StatistikBacaan.dari([4.0, 6.0, 8.0]);
  periksa(
    statistik.minimum == 4.0 &&
        statistik.maksimum == 8.0 &&
        statistik.rataRata == 6.0 &&
        statistik.jumlah == 3,
    'fitur khas: statistik bacaan (min, maks, rata-rata)',
  );
  periksa(
    await melempar<ArgumentError>(() async => StatistikBacaan.dari([])),
    '[gagal] statistik dari daftar kosong ditolak',
  );

  print('=== Interface dan mixin ===');
  final Peralatan unitAerator = Aerator('AER-T');
  final Peralatan unitPompa = Pompa('POM-T');
  periksa(
    unitAerator is BisaOtomatis && unitPompa is! BisaOtomatis,
    'interface BisaOtomatis hanya diterapkan pada Aerator',
  );
  (unitAerator as Aerator).nyalakanOtomatis('uji');
  unitPompa.nyalakan();
  periksa(
    unitAerator.riwayat.length == 2 && unitPompa.riwayat.length == 1,
    'mixin PencatatRiwayat bekerja di Aerator dan Pompa',
  );

  print('=== Interface kalibrasi dan DIP ===');
  final AlatUkur alatPh = SensorPh('PH-I');
  final AlatUkur alatSuhu = SensorSuhu('SUH-I');
  periksa(
    alatPh is BisaDikalibrasi && alatSuhu is! BisaDikalibrasi,
    'interface BisaDikalibrasi hanya diterapkan pada SensorPh',
  );
  final phKal = SensorPh('PH-KAL')..kalibrasi(7.5);
  final bacaanKal = await phKal.baca();
  periksa(
    bacaanKal.nilai == 7.5,
    'kalibrasi menggeser bacaan sensor pH ke nilai acuan',
  );
  periksa(
    await melempar<ArgumentError>(() async => phKal.kalibrasi(20)),
    '[gagal] kalibrasi dengan acuan di luar rentang pH ditolak',
  );
  final perekamBahaya = PeringatanPerekam();
  final pDip = _petak('P-D', aerator: Aerator('AER-D'), pemberi: perekamBahaya);
  pDip.terimaBacaan(Bacaan('OKS-D', JenisUkur.oksigen, 3.0));
  periksa(
    perekamBahaya.pesanTerkirim.length == 1 &&
        perekamBahaya.pesanTerkirim.first.contains('P-D'),
    'DIP: petak mengirim peringatan lewat PeringatanPerekam saat bahaya',
  );
  pDip.terimaBacaan(Bacaan('OKS-D', JenisUkur.oksigen, 2.5));
  periksa(
    perekamBahaya.pesanTerkirim.length == 1,
    'DIP: peringatan tidak dikirim berulang saat petak sudah bahaya',
  );
  final perekamAman = PeringatanPerekam();
  final pTenang = _petak(
    'P-F',
    aerator: Aerator('AER-F'),
    pemberi: perekamAman,
  );
  pTenang.terimaBacaan(Bacaan('OKS-F', JenisUkur.oksigen, 6.0));
  periksa(
    perekamAman.pesanTerkirim.isEmpty,
    'DIP: tidak ada peringatan saat petak aman',
  );

  print('=== Asinkron ===');
  final pembaca = PembacaPetak(batasWaktu: const Duration(milliseconds: 300));
  final sehat = SensorOksigen('OKS-OK');
  final lambat = SensorSuhu('SUH-LAMBAT', jeda: const Duration(seconds: 1));
  final rusak = SensorPh('PH-RUSAK')..matikan();
  final jam = Stopwatch()..start();
  final hasil = await pembaca.bacaSemua([sehat, lambat, rusak]);
  jam.stop();
  periksa(
    hasil.berhasil.length == 1 &&
        hasil.gagal.length == 2 &&
        hasil.gagal.containsKey('SUH-LAMBAT') &&
        hasil.gagal.containsKey('PH-RUSAK'),
    '[gagal] Future.wait: satu alat berhasil, dua alat gagal tercatat',
  );
  periksa(
    jam.elapsedMilliseconds < 900,
    'pembacaan serentak selesai mengikuti batas waktu, bukan jumlah jeda',
  );
  periksa(
    lambat.gagalBeruntun == 1,
    '[gagal] timeout dihitung sebagai kegagalan beruntun alat',
  );
  var diterima = 0;
  await for (final bacaan in pembaca.pantau(
    SensorOksigen('OKS-STREAM', nilaiSimulasi: 4.2),
    interval: const Duration(milliseconds: 20),
    jumlah: 3,
  )) {
    if (bacaan.nilai == 4.2) {
      diterima++;
    }
  }
  periksa(diterima == 3, 'Stream async* mengirim tiga bacaan lewat await for');
  final macet = SensorPh('PH-MACET')..matikan();
  var diterimaMacet = 0;
  await for (final bacaan in pembaca.pantau(
    macet,
    interval: const Duration(milliseconds: 20),
    jumlah: 2,
  )) {
    if (bacaan.nilai >= 0) {
      diterimaMacet++;
    }
  }
  periksa(
    diterimaMacet == 0 && macet.gagalBeruntun == 2,
    '[gagal] pemantauan tetap selesai walau alat tidak merespons',
  );

  print('');
  print('Lulus: $_lulus, gagal: $_gagal, total: ${_lulus + _gagal}');
  if (_gagal > 0) {
    exit(1);
  }
}

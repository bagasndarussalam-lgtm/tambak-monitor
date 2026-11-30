import 'aerator.dart';
import 'alat_ukur.dart';
import 'bacaan.dart';
import 'beridentitas.dart';
import 'jenis_ukur.dart';
import 'komoditas.dart';
import 'kondisi_petak.dart';
import 'pemberi_peringatan.dart';
import 'pencatat_riwayat.dart';
import 'peralatan.dart';
import 'tambak_exception.dart';

/// Satu petak tambak beserta alat ukur, peralatan, dan riwayat bacaannya.
///
/// Urutan alami petak: kondisi terburuk lebih dulu.
class PetakTambak
    with PencatatRiwayat
    implements Comparable<PetakTambak>, Beridentitas {
  /// Kode unik petak.
  @override
  final String id;

  /// Komoditas yang dibudidayakan di petak ini.
  final Komoditas komoditas;

  final PemberiPeringatan _pemberi;
  final List<AlatUkur> _alat = [];
  final List<Peralatan> _peralatan = [];
  final Map<JenisUkur, Bacaan> _bacaanTerkini = {};
  final List<Bacaan> _riwayatBacaan = [];
  double _luasM2 = 100;
  int _jumlahBenih = 0;

  /// Membuat petak dengan [id], [komoditas], dan luas [luasM2] (meter persegi).
  ///
  /// Peringatan kondisi bahaya dikirim lewat [pemberi].
  PetakTambak(
    this.id,
    this.komoditas, {
    required PemberiPeringatan pemberi,
    double luasM2 = 100,
    // ignore: prefer_initializing_formals
  }) : _pemberi = pemberi {
    this.luasM2 = luasM2;
  }

  /// Luas petak dalam meter persegi.
  double get luasM2 => _luasM2;

  /// Mengubah luas petak.
  ///
  /// Melempar [ArgumentError] jika [nilai] tidak positif.
  set luasM2(double nilai) {
    if (nilai <= 0) {
      throw ArgumentError.value(nilai, 'luasM2', 'Luas harus lebih dari 0');
    }
    _luasM2 = nilai;
  }

  /// Jumlah benih yang sudah ditebar.
  int get jumlahBenih => _jumlahBenih;

  /// Kepadatan benih per meter persegi.
  double get kepadatan => _jumlahBenih / _luasM2;

  /// Daftar alat ukur petak (salinan, tidak bisa diubah dari luar).
  List<AlatUkur> get alat => List.unmodifiable(_alat);

  /// Daftar peralatan petak (salinan, tidak bisa diubah dari luar).
  List<Peralatan> get peralatan => List.unmodifiable(_peralatan);

  /// Seluruh bacaan yang pernah diterima, sesuai urutan.
  List<Bacaan> get riwayatBacaan => List.unmodifiable(_riwayatBacaan);

  /// Menambahkan [alatBaru] ke petak.
  ///
  /// Melempar [AturanBisnisException] jika petak sudah punya alat ukur
  /// dengan jenis yang sama.
  void tambahAlat(AlatUkur alatBaru) {
    if (_alat.any((a) => a.jenis == alatBaru.jenis)) {
      throw AturanBisnisException(
        id,
        'Petak $id sudah punya sensor ${alatBaru.jenis.name}.',
      );
    }
    _alat.add(alatBaru);
  }

  /// Menambahkan [unit] peralatan ke petak.
  void tambahPeralatan(Peralatan unit) => _peralatan.add(unit);

  /// Menyimpan [bacaan], mengirim peringatan jika petak baru menjadi bahaya,
  /// dan menerapkan aturan aerator.
  ///
  /// Jika oksigen di bawah ambang komoditas, semua aerator petak dinyalakan.
  /// Melempar [AturanBisnisException] jika petak tidak punya aerator.
  void terimaBacaan(Bacaan bacaan) {
    final sebelumnya = kondisi;
    _bacaanTerkini[bacaan.jenis] = bacaan;
    _riwayatBacaan.add(bacaan);
    catat('Bacaan $bacaan');
    if (sebelumnya != KondisiPetak.bahaya && kondisi == KondisiPetak.bahaya) {
      _pemberi.kirim('Petak $id masuk kondisi bahaya: $bacaan');
    }
    if (bacaan.jenis == JenisUkur.oksigen &&
        bacaan.nilai < komoditas.oksigenMin) {
      _pastikanAeratorAktif(bacaan);
    }
  }

  void _pastikanAeratorAktif(Bacaan bacaan) {
    final daftar = _peralatan.whereType<Aerator>().toList();
    if (daftar.isEmpty) {
      throw AturanBisnisException(
        id,
        'Petak $id tidak punya aerator padahal oksigen ${bacaan.nilai} '
        'di bawah ambang ${komoditas.oksigenMin}.',
      );
    }
    for (final aerator in daftar) {
      if (!aerator.aktif) {
        aerator.nyalakanOtomatis(
          'Oksigen ${bacaan.nilai} di bawah ambang ${komoditas.oksigenMin}',
        );
      }
    }
  }

  /// Kondisi petak berdasarkan bacaan terbaru tiap jenis ukur.
  ///
  /// Diambil dari bacaan yang paling buruk.
  KondisiPetak get kondisi {
    var terburuk = KondisiPetak.aman;
    for (final bacaan in _bacaanTerkini.values) {
      final tingkat = _nilaiBacaan(bacaan);
      if (tingkat.tingkat > terburuk.tingkat) {
        terburuk = tingkat;
      }
    }
    return terburuk;
  }

  KondisiPetak _nilaiBacaan(Bacaan bacaan) {
    return switch (bacaan.jenis) {
      JenisUkur.oksigen => _nilaiRentang(
        bacaan.nilai,
        komoditas.oksigenMin,
        double.infinity,
        1.0,
      ),
      JenisUkur.suhu => _nilaiRentang(
        bacaan.nilai,
        komoditas.suhuMin,
        komoditas.suhuMax,
        1.0,
      ),
      JenisUkur.ph => _nilaiRentang(
        bacaan.nilai,
        komoditas.phMin,
        komoditas.phMax,
        0.3,
      ),
    };
  }

  KondisiPetak _nilaiRentang(
    double nilai,
    double minimum,
    double maksimum,
    double margin,
  ) {
    if (nilai < minimum || nilai > maksimum) {
      return KondisiPetak.bahaya;
    }
    if (nilai < minimum + margin || nilai > maksimum - margin) {
      return KondisiPetak.waspada;
    }
    return KondisiPetak.aman;
  }

  /// Menebar [jumlah] benih ke petak.
  ///
  /// Melempar [ArgumentError] jika [jumlah] tidak positif, dan
  /// [AturanBisnisException] jika petak sedang berstatus bahaya.
  void tebarBenih(int jumlah) {
    if (jumlah <= 0) {
      throw ArgumentError.value(
        jumlah,
        'jumlah',
        'Jumlah benih harus lebih dari 0',
      );
    }
    if (kondisi == KondisiPetak.bahaya) {
      throw AturanBisnisException(
        id,
        'Petak $id berstatus bahaya, penebaran benih ditolak.',
      );
    }
    _jumlahBenih += jumlah;
    catat('Menebar $jumlah benih');
  }

  /// Mematikan [unit] milik petak ini.
  ///
  /// Melempar [AturanBisnisException] jika [unit] adalah aerator dan petak
  /// sedang berstatus bahaya.
  void matikanPeralatan(Peralatan unit) {
    if (!_peralatan.contains(unit)) {
      throw ArgumentError('${unit.nama} ${unit.id} bukan milik petak $id.');
    }
    if (unit is Aerator && kondisi == KondisiPetak.bahaya) {
      throw AturanBisnisException(
        id,
        '${unit.nama} ${unit.id} tidak boleh dimatikan '
        'saat petak $id berstatus bahaya.',
      );
    }
    unit.matikan();
  }

  @override
  int compareTo(PetakTambak other) =>
      other.kondisi.tingkat.compareTo(kondisi.tingkat);

  @override
  String toString() => 'Petak $id (${komoditas.nama}): ${kondisi.label}';
}

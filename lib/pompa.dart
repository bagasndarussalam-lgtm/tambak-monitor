import 'peralatan.dart';

/// Peralatan pengalir dan penguras air petak.
class Pompa extends Peralatan {
  /// Membuat pompa dengan [id].
  Pompa(String id) : super(id, 'Pompa');

  @override
  String get fungsi => 'Mengalirkan atau menguras air';
}

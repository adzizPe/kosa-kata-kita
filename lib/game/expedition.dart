import 'engine.dart';

/// Read directly from the current player's completed levels. Neither the save
/// format nor the economy needs a separate entry for a souvenir.
class Expedition {
  const Expedition._(this.index, this.title);
  final int index;
  final String title;
  static const _names = [
    'Teluk Bintang',
    'Selat Aurora',
    'Pulau Fajar',
    'Karang Mutiara',
    'Laguna Biru',
    'Tanjung Embun',
    'Arus Perak',
    'Pantai Senja',
    'Laut Kristal',
    'Atol Pelangi',
    'Muara Rembulan',
    'Teluk Cemara',
    'Pulau Angin',
    'Selat Pirus',
    'Taman Koral',
    'Pasir Emas',
    'Laguna Kabut',
    'Tanjung Selatan',
    'Karang Lentera',
    'Samudra Sunyi',
    'Ombak Safir',
    'Laut Purnama',
    'Kepulauan Awan',
    'Teluk Zamrud',
    'Tebing Jingga',
    'Pantai Harapan',
    'Pulau Kenari',
    'Karang Kipas',
    'Selat Merah',
    'Lautan Cahaya',
    'Teluk Delima',
    'Laguna Ungu',
    'Atol Kelana',
    'Tanjung Surya',
    'Laut Kencana',
    'Kepulauan Embun',
    'Pantai Giok',
    'Muara Mentari',
    'Terumbu Intan',
    'Pusaran Bintang',
    'Palung Biru',
    'Pulau Pelita',
    'Karang Berlian',
    'Laut Cermin',
    'Tanjung Awan',
    'Laguna Bulan',
    'Pantai Cahaya',
    'Selat Emas',
    'Gerbang Langit',
    'Ujung Samudra',
  ];
  static final values = List<Expedition>.unmodifiable([
    for (final (i, title) in _names.indexed) Expedition._(i, title),
  ]);
  static final bay = values.first, strait = values[1], island = values[2];
  String get asset => const ['paus', 'pari', 'penyu'][index % 3];
  String get description => index >= 3
      ? 'Panorama $title'
      : const [
          'Paus bercahaya',
          'Pari di bawah cahaya aurora',
          'Penyu menyambut fajar',
        ][index % 3];
  static const length = 10;
  int get first => index * length + 1;
  int get last => first + length - 1;
  String get number => (index + 1).toString().padLeft(2, '0');
  String get picture => 'assets/expedition/$asset.png';
  static Expedition ofLevel(int level) => values[(level - 1) ~/ length];
  int count(Progress p) =>
      p.completed.where((id) => id >= first && id <= last).length;
  bool earned(Progress p) => count(p) == length;
  static int collected(Progress p) => values.where((e) => e.earned(p)).length;
}

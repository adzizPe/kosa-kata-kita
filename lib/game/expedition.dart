import 'engine.dart';

/// Read directly from the current player's completed levels. Neither the save
/// format nor the economy needs a separate entry for a souvenir.
enum Expedition {
  bay('Teluk Bintang', 'paus', 'Paus bercahaya di Teluk Bintang'),
  strait('Selat Aurora', 'pari', 'Pari di bawah cahaya aurora'),
  island('Pulau Fajar', 'penyu', 'Penyu menyambut fajar');

  const Expedition(this.title, this.asset, this.description);
  final String title, asset, description;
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

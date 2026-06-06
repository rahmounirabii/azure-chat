/// Formate un nombre en notation compacte « 12.5K » / « 1.2M ».
///
/// Suffixe latin volontaire (usage standard des apps du genre, y compris en
/// interface arabe) — plus stable que `NumberFormat.compact` dont la sortie
/// varie selon la locale.
String formatCompact(int value) {
  if (value >= 1000000) {
    final m = value / 1000000;
    return '${m.toStringAsFixed(m >= 10 ? 0 : 1)}M';
  }
  if (value >= 1000) {
    final k = value / 1000;
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}K';
  }
  return '$value';
}

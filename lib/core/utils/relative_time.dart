/// Libellé temporel relatif en arabe (« الآن », « منذ ٥ د », « أمس »).
///
/// Utilisé pour les contenus serveur (Moments réels) ; les mocks gardent
/// leurs libellés fixes. Localisation EN à étendre avec les .arb si besoin.
String relativeTimeLabel(DateTime momentUtc) {
  final diff = DateTime.now().toUtc().difference(momentUtc.toUtc());
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
  if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
  if (diff.inDays == 1) return 'أمس';
  return 'منذ ${diff.inDays} يوم';
}

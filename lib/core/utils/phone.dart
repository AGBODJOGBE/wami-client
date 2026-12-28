import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../adaptive/dialogs.dart';

/// Ouvre le composeur avec ce numéro (l'utilisateur lance l'appel lui-même).
/// Si le téléphone ne sait pas appeler (tablette, simulateur), affiche le numéro.
Future<void> callNumber(BuildContext context, String number) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri(scheme: 'tel', path: number.replaceAll(' ', '')));
  } on Exception {
    ok = false;
  }
  if (!ok && context.mounted) showWamiToast(context, 'Appelez le $number');
}

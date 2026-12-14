import 'package:web/web.dart' as web;

/// Ouvre une page du service PHP ; [returnHere] ramène ensuite à l'écran actuel.
void openAuthPage(String page, {bool returnHere = true}) {
  final location = web.window.location;
  final next = '${location.pathname}${location.hash}';
  final query = returnHere ? '?next=${Uri.encodeQueryComponent(next)}' : '';
  location.assign('/auth/$page$query');
}

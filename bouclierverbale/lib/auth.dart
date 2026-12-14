import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'auth_navigation_stub.dart'
    if (dart.library.js_interop) 'auth_navigation_web.dart';

/// Désactivable en développement local : --dart-define=REQUIRE_LOGIN=false
const bool requireLogin = bool.fromEnvironment(
  'REQUIRE_LOGIN',
  defaultValue: true,
);

class AuthSession {
  const AuthSession({required this.loggedIn, this.email, this.role});

  const AuthSession.signedOut() : this(loggedIn: false);

  final bool loggedIn;
  final String? email;
  final String? role;
}

abstract class AuthClient {
  Future<AuthSession> fetch();
}

class SignedInAuthClient implements AuthClient {
  const SignedInAuthClient();

  @override
  Future<AuthSession> fetch() async =>
      const AuthSession(loggedIn: true, role: 'user');
}

/// Interroge le service PHP installé dans /auth/ (même site, cookie de session).
class HttpAuthClient implements AuthClient {
  const HttpAuthClient({this.endpoint = '/auth/api/me.php'});

  final String endpoint;

  @override
  Future<AuthSession> fetch() async {
    try {
      final response = await http
          .get(Uri.base.resolve(endpoint))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return const AuthSession.signedOut();
      final data = jsonDecode(response.body);
      if (data is! Map || data['loggedIn'] != true) {
        return const AuthSession.signedOut();
      }
      return AuthSession(
        loggedIn: true,
        email: data['email'] as String?,
        role: data['role'] as String?,
      );
    } on Object {
      return const AuthSession.signedOut();
    }
  }
}

class AuthController extends ChangeNotifier {
  AuthController(this._client);

  final AuthClient _client;
  AuthSession? _session;

  bool get loaded => _session != null;
  bool get loggedIn => _session?.loggedIn ?? false;
  AuthSession? get session => _session;

  Future<void> load() async {
    _session = await _client.fetch();
    notifyListeners();
  }
}

class AuthScope extends InheritedNotifier<AuthController> {
  const AuthScope({
    super.key,
    required AuthController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthScope>()?.notifier;
}

/// Affiche [child] seulement si l'utilisateur est connecté.
/// Sans [AuthScope], le contenu reste visible.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.maybeOf(context);
    if (auth == null || auth.loggedIn) return child;
    return const LoginRequiredScreen();
  }
}

class LoginRequiredScreen extends StatelessWidget {
  const LoginRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion requise')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Connectez-vous pour jouer',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Les duels et les questionnaires sont réservés aux '
                  'membres. Vos confidences, vos favoris et l\'aide restent '
                  'accessibles à tout le monde.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Se connecter'),
                  onPressed: () => openAuthPage('login.php'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Créer un compte'),
                  onPressed: () => openAuthPage('register.php'),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: const Text('Retour'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton de l'accueil : connexion ou accès à l'espace membre.
class AuthAction extends StatelessWidget {
  const AuthAction({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.maybeOf(context);
    if (auth == null || !auth.loaded) return const SizedBox.shrink();
    return auth.loggedIn
        ? IconButton(
            tooltip: 'Mon compte',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => openAuthPage('dashboard.php', returnHere: false),
          )
        : TextButton.icon(
            icon: const Icon(Icons.login_rounded),
            label: const Text('Connexion'),
            onPressed: () => openAuthPage('login.php'),
          );
  }
}

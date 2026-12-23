import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../../services/services.dart';
import 'login_screen.dart';
import '../profile/profile_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<UserModel?> _user = Services.auth.currentUser();

  void _refresh() {
    setState(() {
      _user = Services.auth.currentUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _user,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Erreur : ${snapshot.error}')),
          );
        }
        final user = snapshot.data;
        if (user == null) return LoginScreen(onAuthenticated: _refresh);

        // Écran d'accueil provisoire, à remplacer par le fil d'actualité.
        return Scaffold(
          appBar: AppBar(
            title: const Text('Accueil'),
            actions: [
              IconButton(
                icon: const Icon(Icons.person),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ProfileScreen(userId: user.id, onLoggedOut: _refresh),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Center(child: Text('Connecté : ${user.username}')),
        );
      },
    );
  }
}

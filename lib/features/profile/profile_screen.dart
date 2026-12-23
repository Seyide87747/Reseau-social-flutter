import 'package:material_ui/material_ui.dart';

import '../../models/profile_model.dart';
import '../../services/services.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String userId;
  final VoidCallback? onLoggedOut;

  const ProfileScreen({super.key, required this.userId, this.onLoggedOut});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<ProfileModel> _profile = Services.social.getProfile(
    widget.userId,
  );
  bool _busy = false;

  void _reload() {
    setState(() {
      _profile = Services.social.getProfile(widget.userId);
    });
  }

  Future<void> _toggleFollow(ProfileModel p) async {
    setState(() {
      _busy = true;
    });
    try {
      if (p.isFollowing) {
        await Services.social.unfollow(p.id);
      } else {
        await Services.social.follow(p.id);
      }
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _edit(ProfileModel p) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(profile: p)),
    );
    if (saved == true) _reload();
  }

  Future<void> _logout() async {
    await Services.auth.logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onLoggedOut?.call();
  }

  Widget _stat(String label, int value) {
    return Column(
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleLarge),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProfileModel>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: const Text('Profil')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Profil')),
            body: Center(child: Text('Erreur : ${snapshot.error}')),
          );
        }
        final p = snapshot.data!;
        return Scaffold(
          appBar: AppBar(title: Text('@${p.username}')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  child: Text(
                    p.username.isEmpty ? '?' : p.username[0].toUpperCase(),
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  p.username,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  p.bio.isEmpty ? 'Pas encore de bio.' : p.bio,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _stat('Publications', p.postsCount),
                  _stat('Abonnés', p.followersCount),
                  _stat('Abonnements', p.followingCount),
                ],
              ),
              const SizedBox(height: 24),
              if (p.isMe) ...[
                FilledButton(
                  onPressed: () => _edit(p),
                  child: const Text('Modifier le profil'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _logout,
                  child: const Text('Se déconnecter'),
                ),
              ] else
                FilledButton(
                  onPressed: _busy ? null : () => _toggleFollow(p),
                  child: Text(p.isFollowing ? 'Se désabonner' : "S'abonner"),
                ),
            ],
          ),
        );
      },
    );
  }
}

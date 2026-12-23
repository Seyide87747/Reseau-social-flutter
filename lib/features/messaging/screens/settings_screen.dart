import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/app_theme.dart';
import '../../../services/services.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.onLoggedOut});

  final VoidCallback? onLoggedOut;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _kPushNotifications = 'settings_push_notifications';
  static const _kPrivateMessages = 'settings_private_messages';

  bool _pushNotifications = true;
  bool _privateMessages = true;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _pushNotifications = prefs.getBool(_kPushNotifications) ?? true;
      _privateMessages = prefs.getBool(_kPrivateMessages) ?? true;
    });
  }

  Future<void> _setPushNotifications(bool value) async {
    setState(() => _pushNotifications = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPushNotifications, value);
  }

  Future<void> _setPrivateMessages(bool value) async {
    setState(() => _privateMessages = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPrivateMessages, value);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _loggingOut = true);
    try {
      await Services.auth.logout();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      widget.onLoggedOut?.call();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Déconnexion effectuée.')));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erreur lors de la déconnexion.'),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loggingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Notifications push'),
            subtitle: const Text('Likes, commentaires et nouveaux abonnés'),
            value: _pushNotifications,
            onChanged: _setPushNotifications,
          ),
          SwitchListTile(
            title: const Text('Messages privés'),
            subtitle: const Text('Autoriser les discussions 1 à 1'),
            value: _privateMessages,
            onChanged: _setPrivateMessages,
          ),
          const Divider(),
          ListTile(
            leading: _loggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout, color: AppTheme.error),
            title: const Text('Déconnexion'),
            onTap: _loggingOut ? null : _confirmLogout,
          ),
        ],
      ),
    );
  }
}

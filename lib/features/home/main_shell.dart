import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../feed/screens/feed_screen.dart';
import '../messaging/screens/conversations_screen.dart';
import '../profile/profile_screen.dart';
import '../social/screens/search_users_screen.dart';

class MainShell extends StatefulWidget {
  final UserModel user;
  final VoidCallback onLoggedOut;

  const MainShell({super.key, required this.user, required this.onLoggedOut});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  int _profileRefreshToken = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      FeedScreen(currentUserId: widget.user.id),
      SearchUsersScreen(currentUserId: widget.user.id),
      ConversationsScreen(currentUserId: widget.user.id),
      ProfileScreen(
        userId: widget.user.id,
        currentUserId: widget.user.id,
        onLoggedOut: widget.onLoggedOut,
        refreshToken: _profileRefreshToken,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
            if (index == 3) _profileRefreshToken++;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../models/author_model.dart';
import '../../../services/services.dart';
import '../../profile/profile_screen.dart';

class SearchUsersScreen extends StatefulWidget {
  final String currentUserId;

  const SearchUsersScreen({super.key, required this.currentUserId});

  @override
  State<SearchUsersScreen> createState() => _SearchUsersScreenState();
}

class _SearchUsersScreenState extends State<SearchUsersScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _loading = false;
  bool _hasSearched = false;
  String? _error;
  List<AuthorModel> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final q = value.trim();
    if (q.isEmpty) {
      setState(() {
        _loading = false;
        _hasSearched = false;
        _error = null;
        _results = const [];
      });
      return;
    }
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(q));
  }

  Future<void> _search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
      _hasSearched = true;
    });
    try {
      final list = await Services.social.searchUsers(q);
      if (!mounted || _controller.text.trim() != q) return;
      setState(() {
        _results = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.padding),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: _onQueryChanged,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Rechercher un utilisateur...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Effacer',
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.padding),
          child: Text('Erreur : $_error', textAlign: TextAlign.center),
        ),
      );
    }
    if (!_hasSearched) {
      return const Center(
        child: Text("Saisissez un nom d'utilisateur pour rechercher."),
      );
    }
    if (_results.isEmpty) {
      return const Center(child: Text('Aucun utilisateur trouvé.'));
    }

    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = _results[index];
        final initial = user.username.isNotEmpty
            ? user.username[0].toUpperCase()
            : '?';

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            backgroundImage: user.photoUrl.isNotEmpty
                ? NetworkImage(user.photoUrl)
                : null,
            onBackgroundImageError: user.photoUrl.isNotEmpty ? (_, _) {} : null,
            child: Text(initial),
          ),
          title: Text('@${user.username}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(
                  userId: user.id,
                  currentUserId: widget.currentUserId,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

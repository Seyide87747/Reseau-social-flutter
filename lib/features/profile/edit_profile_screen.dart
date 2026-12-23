import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../models/profile_model.dart';
import '../../services/services.dart';

class EditProfileScreen extends StatefulWidget {
  final ProfileModel profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _username = TextEditingController(text: widget.profile.username);
  late final _bio = TextEditingController(text: widget.profile.bio);
  final ImagePicker _picker = ImagePicker();

  Uint8List? _photoBytes;
  String? _photoName;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBytes = bytes;
        _photoName = file.name;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = "Impossible de sélectionner la photo : $e");
    }
  }

  Future<void> _save() async {
    final name = _username.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = "Le nom d'utilisateur est obligatoire.";
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await Services.auth.updateProfile(
        username: name,
        bio: _bio.text.trim(),
        photoBytes: _photoBytes,
        photoName: _photoName,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _saving = false;
      });
    }
  }

  Widget _buildAvatar() {
    final initial = widget.profile.username.isNotEmpty
        ? widget.profile.username[0].toUpperCase()
        : '?';

    if (_photoBytes != null) {
      return CircleAvatar(
        radius: 44,
        backgroundImage: MemoryImage(_photoBytes!),
      );
    }
    return CircleAvatar(
      radius: 44,
      backgroundColor: AppTheme.primary,
      foregroundColor: Colors.white,
      backgroundImage: widget.profile.photoUrl.isNotEmpty
          ? NetworkImage(widget.profile.photoUrl)
          : null,
      onBackgroundImageError: widget.profile.photoUrl.isNotEmpty
          ? (_, _) {}
          : null,
      child: Text(initial, style: const TextStyle(fontSize: 32)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                _buildAvatar(),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _saving ? null : _pickPhoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(
                    _photoBytes == null
                        ? 'Changer la photo'
                        : 'Choisir une autre photo',
                  ),
                ),
                if (_photoBytes != null)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                            _photoBytes = null;
                            _photoName = null;
                          }),
                    child: const Text('Annuler la nouvelle photo'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _username,
            decoration: const InputDecoration(labelText: "Nom d'utilisateur"),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bio,
            maxLines: 3,
            maxLength: 160,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: AppTheme.error)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Enregistrement...' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}

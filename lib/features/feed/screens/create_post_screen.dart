import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../models/post_model.dart';
import '../../../services/services.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _textController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  XFile? _pickedFile;
  Uint8List? _imageBytes;
  bool _publishing = false;
  String? _error;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedFile = file;
        _imageBytes = bytes;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = "Impossible de sélectionner l'image : $e");
    }
  }

  void _removeImage() {
    setState(() {
      _pickedFile = null;
      _imageBytes = null;
    });
  }

  Future<void> _publish() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Écrivez un texte avant de publier.');
      return;
    }

    setState(() {
      _publishing = true;
      _error = null;
    });
    try {
      final created = await Services.posts.createPost(
        text: text,
        imagePath: _pickedFile?.path,
        imageBytes: _imageBytes,
        imageName: _pickedFile?.name,
      );
      if (!mounted) return;
      Navigator.of(context).pop<PostModel>(created);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _publishing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle publication')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.padding),
        children: [
          TextField(
            controller: _textController,
            maxLines: 6,
            maxLength: 2000,
            decoration: const InputDecoration(
              hintText: 'Partagez quelque chose...',
            ),
          ),
          const SizedBox(height: 12),
          if (_imageBytes != null) ...[
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  child: Image.memory(
                    _imageBytes!,
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      tooltip: "Retirer l'image",
                      onPressed: _publishing ? null : _removeImage,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: _publishing ? null : _pickImage,
            icon: const Icon(Icons.image_outlined),
            label: Text(
              _imageBytes == null ? 'Ajouter une image' : "Changer l'image",
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppTheme.error)),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _publishing ? null : _publish,
            child: _publishing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Publier'),
          ),
        ],
      ),
    );
  }
}

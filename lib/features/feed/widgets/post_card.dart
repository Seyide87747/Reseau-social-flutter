import 'package:material_ui/material_ui.dart';

import '../../../core/app_theme.dart';
import '../../../core/time_format.dart';
import '../../../models/post_model.dart';

class PostCard extends StatelessWidget {
  final PostModel post;
  final bool isOwner;
  final VoidCallback onToggleLike;
  final VoidCallback onOpenComments;
  final VoidCallback onOpenAuthorProfile;
  final VoidCallback? onDelete;

  const PostCard({
    super.key,
    required this.post,
    required this.isOwner,
    required this.onToggleLike,
    required this.onOpenComments,
    required this.onOpenAuthorProfile,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final username = post.author.username;
    final initial = username.isNotEmpty ? username[0].toUpperCase() : '?';

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppTheme.padding,
        vertical: 6,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: onOpenAuthorProfile,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    backgroundImage: post.author.photoUrl.isNotEmpty
                        ? NetworkImage(post.author.photoUrl)
                        : null,
                    onBackgroundImageError: post.author.photoUrl.isNotEmpty
                        ? (_, _) {}
                        : null,
                    child: Text(initial),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: onOpenAuthorProfile,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@$username',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          formatRelativeTime(post.createdAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isOwner && onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Supprimer la publication',
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(post.text),
            if (post.imageUrl.isNotEmpty) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: Image.network(
                  post.imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const SizedBox(
                      height: 180,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (_, _, _) => Container(
                    height: 140,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 6),
            const Divider(height: 1),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onToggleLike,
                  icon: Icon(
                    post.likedByMe ? Icons.favorite : Icons.favorite_border,
                    color: post.likedByMe ? AppTheme.error : null,
                  ),
                  label: Text('${post.likesCount}'),
                ),
                TextButton.icon(
                  onPressed: onOpenComments,
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: Text('${post.commentsCount}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

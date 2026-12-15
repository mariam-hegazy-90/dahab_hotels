/// What the photo viewer screen needs: which photos, which one to open
/// first, and the name shown in its top bar.
class PhotoViewerArgs {
  const PhotoViewerArgs({
    required this.images,
    required this.initialIndex,
    required this.title,
  });

  final List<String> images;
  final int initialIndex;
  final String title;
}

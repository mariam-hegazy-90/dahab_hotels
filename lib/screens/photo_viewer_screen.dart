import 'package:flutter/material.dart';

import '../models/photo_viewer_args.dart';
import '../theme/app_theme.dart';

/// Full screen photos, one swipe each, zoom with two fingers.
class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({super.key, required this.args});

  final PhotoViewerArgs args;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _controller =
      PageController(initialPage: widget.args.initialIndex);
  late int _index = widget.args.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: AppColors.card,
        elevation: 0,
        title: Text(
          widget.args.title,
          style: const TextStyle(fontSize: 15, color: AppColors.card),
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${_index + 1} / ${widget.args.images.length}',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.onImageFaint),
              ),
            ),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.args.images.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) => InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Center(
            child: Image.asset(
              widget.args.images[index],
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.image_not_supported,
                color: AppColors.onImageFaint,
                size: 48,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

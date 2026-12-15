import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'hotel_photo.dart';

/// The photo gallery at the top of the details page.
/// Swipe to move between photos, tap one to open the full screen viewer.
/// A place with one photo shows no counter and no dots.
class PhotoGallery extends StatefulWidget {
  const PhotoGallery({
    super.key,
    required this.images,
    required this.onTapPhoto,
    this.height = 280,
    this.leading,
    this.trailing,
  });

  final List<String> images;

  /// Called with the index of the photo that was tapped.
  final ValueChanged<int> onTapPhoto;

  final double height;

  /// A button that floats on the top left, e.g. back.
  final Widget? leading;

  /// A button that floats on the top right, e.g. the heart.
  final Widget? trailing;

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _hasMany => widget.images.length > 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (widget.images.isEmpty)
              // No photo at all: the same grey box the cards use.
              HotelPhoto(
                path: '',
                height: widget.height,
                borderRadius: 0,
                iconSize: 44,
              )
            else
              PageView.builder(
                controller: _controller,
                itemCount: widget.images.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => widget.onTapPhoto(index),
                  child: HotelPhoto(
                    path: widget.images[index],
                    height: widget.height,
                    borderRadius: 0,
                    iconSize: 44,
                  ),
                ),
              ),

            // A soft dark edge at the top and the bottom, so the white
            // buttons and the counter stay readable on bright photos.
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      AppColors.scrimSoft,
                      Colors.transparent,
                      AppColors.scrimSoft,
                    ],
                    stops: <double>[0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (widget.leading != null) widget.leading!,
                    const Spacer(),
                    if (widget.trailing != null) widget.trailing!,
                  ],
                ),
              ),
            ),

            if (_hasMany)
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.scrimStrong,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_index + 1} / ${widget.images.length}',
                    style: AppTextStyles.label.copyWith(color: AppColors.card),
                  ),
                ),
              ),

            if (_hasMany)
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      List<Widget>.generate(widget.images.length, (index) {
                    final active = index == _index;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 7,
                      width: active ? 20 : 7,
                      decoration: BoxDecoration(
                        color: active ? AppColors.card : AppColors.onImageFaint,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

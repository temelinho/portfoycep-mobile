import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/property_photo.dart';

/// Photos of a property, one at a time. Pressing one opens it in full size.
class PhotoGallery extends StatefulWidget {
  const PhotoGallery({
    super.key,
    required this.photos,
    this.isFullScreen = false,
    this.initialPage = 0,
  });

  final List<PropertyPhoto> photos;
  final bool isFullScreen;
  final int initialPage;

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  late final _pages = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int by) => _pages.animateToPage(
    _page + by,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  void _open() => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text('Fotoğraflar'),
        ),
        body: PhotoGallery(
          photos: widget.photos,
          isFullScreen: true,
          initialPage: _page,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final count = widget.photos.length;
    // Photos may have been deleted meanwhile.
    final page = _page.clamp(0, count - 1);

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pages,
          itemCount: count,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) {
            final image = Image.memory(
              widget.photos[index].data,
              fit: widget.isFullScreen ? BoxFit.contain : BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              semanticLabel: '${index + 1}. fotoğraf',
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image_outlined),
            );
            return widget.isFullScreen
                ? InteractiveViewer(child: image)
                : GestureDetector(onTap: _open, child: image);
          },
        ),
        Positioned(
          right: AppSpacing.md,
          bottom: AppSpacing.md,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x990A0E27),
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                '${page + 1}/$count',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
        // A mouse cannot swipe.
        if (page > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: _TurnButton(
              icon: Icons.chevron_left,
              tooltip: 'Önceki fotoğraf',
              onPressed: () => _turn(-1),
            ),
          ),
        if (page < count - 1)
          Align(
            alignment: Alignment.centerRight,
            child: _TurnButton(
              icon: Icons.chevron_right,
              tooltip: 'Sonraki fotoğraf',
              onPressed: () => _turn(1),
            ),
          ),
      ],
    );
  }
}

class _TurnButton extends StatelessWidget {
  const _TurnButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: const Color(0x660A0E27),
      foregroundColor: Colors.white,
    ),
    icon: Icon(icon),
    onPressed: onPressed,
  );
}

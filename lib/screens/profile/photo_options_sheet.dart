import 'package:flutter/material.dart';

enum PhotoOption {
  camera('Fotoğraf çek', Icons.photo_camera_outlined),
  gallery('Galeriden seç', Icons.photo_library_outlined),
  remove('Fotoğrafı kaldır', Icons.delete_outline);

  const PhotoOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Asks where the photo comes from. Returns null when the sheet is closed.
class PhotoOptionsSheet extends StatelessWidget {
  const PhotoOptionsSheet({super.key, required this.options});

  final List<PhotoOption> options;

  static Future<PhotoOption?> show(
    BuildContext context,
    List<PhotoOption> options,
  ) => showModalBottomSheet<PhotoOption>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => PhotoOptionsSheet(options: options),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              ListTile(
                leading: Icon(option.icon),
                title: Text(option.label),
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
  }
}

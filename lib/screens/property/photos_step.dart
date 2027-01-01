import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/property_photo.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/property_photos_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_view.dart';

enum _PhotoAction {
  cover('Kapak yap'),
  forward('Öne al'),
  backward('Arkaya al'),
  remove('Sil');

  const _PhotoAction(this.label);

  final String label;
}

/// Third step of the property form (FR-PRP-03).
class PhotosStep extends StatelessWidget {
  const PhotosStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PropertyPhotosProvider>();
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'En fazla ${PropertyPhoto.maxCount} fotoğraf ekleyin. İlk fotoğraf '
          'kapaktır.',
          style: text.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        StateView(
          state: provider.state,
          onRetry: provider.reload,
          emptyMessage: '',
          builder: (context, photos) => _PhotoGrid(photos: photos),
        ),
      ],
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.photos});

  final List<PropertyPhoto> photos;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PropertyPhotosProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final canAdd = isOnline && provider.roomLeft > 0;

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
      } on AppException catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
      }
    }

    Future<void> perform(_PhotoAction action, PropertyPhoto photo) async {
      if (action == _PhotoAction.remove) {
        final isConfirmed = await ConfirmDialog.show(
          context,
          title: 'Fotoğrafı sil',
          message: 'Bu fotoğraf ilandan kalıcı olarak silinecek.',
          confirmLabel: 'Sil',
          isDestructive: true,
        );
        if (!isConfirmed) return;
      }
      await run(
        () => switch (action) {
          _PhotoAction.cover => provider.makeCover(photo),
          _PhotoAction.forward => provider.move(photo, forward: true),
          _PhotoAction.backward => provider.move(photo, forward: false),
          _PhotoAction.remove => provider.remove(photo),
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: canAdd
              ? () => run(() => provider.pick(fromCamera: false))
              : null,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Fotoğraf seç'),
        ),
        if (provider.hasCamera) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: canAdd
                ? () => run(() => provider.pick(fromCamera: true))
                : null,
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Fotoğraf çek'),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (index, photo) in photos.indexed)
              _Tile(
                image: MemoryImage(photo.data),
                label: index == 0 ? 'Kapak' : '${index + 1}. fotoğraf',
                corner: PopupMenuButton<_PhotoAction>(
                  tooltip: '${index + 1}. fotoğrafın işlemleri',
                  enabled: isOnline && !provider.isBusy,
                  icon: const _CornerIcon(Icons.more_vert),
                  onSelected: (action) => perform(action, photo),
                  itemBuilder: (context) => [
                    for (final action in _PhotoAction.values)
                      if (switch (action) {
                        _PhotoAction.cover => index > 0,
                        _PhotoAction.forward => index > 0,
                        _PhotoAction.backward => index < photos.length - 1,
                        _PhotoAction.remove => provider.canRemove,
                      })
                        PopupMenuItem(value: action, child: Text(action.label)),
                  ],
                ),
              ),
            for (final upload in provider.uploads)
              _Tile(
                image: MemoryImage(upload.source),
                isFaded: true,
                label: upload.error?.message ?? 'Yükleniyor',
                center: upload.error == null
                    ? const CircularProgressIndicator()
                    : IconButton.filled(
                        tooltip: 'Tekrar dene',
                        icon: const Icon(Icons.refresh),
                        onPressed: isOnline
                            ? () => provider.retry(upload)
                            : null,
                      ),
                corner: upload.error == null
                    ? null
                    : IconButton(
                        tooltip: 'Vazgeç',
                        icon: const _CornerIcon(Icons.close),
                        onPressed: () => provider.discard(upload),
                      ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.image,
    required this.label,
    this.corner,
    this.center,
    this.isFaded = false,
  });

  final ImageProvider image;
  final String label;
  final Widget? corner;
  final Widget? center;

  /// Not saved yet.
  final bool isFaded;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            opacity: AlwaysStoppedAnimation(isFaded ? 0.4 : 1),
            errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black12),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              width: double.infinity,
              color: const Color(0x990A0E27),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                label,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: Colors.white),
              ),
            ),
          ),
          if (center case final center?) Center(child: center),
          if (corner case final corner?)
            Align(alignment: Alignment.topRight, child: corner),
        ],
      ),
    );
  }
}

/// Can be seen on light and dark photos.
class _CornerIcon extends StatelessWidget {
  const _CornerIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0x990A0E27),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

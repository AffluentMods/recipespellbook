import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_localizations.dart';
import '../../models/recipe_extras.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';
import '../../utils/platform_utils.dart' show supportsCamera;
import '../../utils/responsive_utils.dart';
import 'app_controls.dart';
import 'recipe_image.dart';

/// Photos a recipe can have beside its main one.
const maxExtraPhotos = 10;

/// Where [photo] is shown from: the file on this device, else its cloud copy.
String? extraPhotoSource(RecipePhoto photo) {
  final path = photo.path;
  if (path != null && (photo.serverPath == null || FileExistsCache.exists(path))) return path;
  return photo.serverPath;
}

/// The strip of further photos in the recipe editor. Picked files are kept
/// where the picker put them; saving the recipe moves them into the app.
class RecipeExtraPhotosEditor extends StatelessWidget {
  const RecipeExtraPhotosEditor({super.key, required this.photos, required this.onChanged});

  final List<RecipePhoto> photos;
  final ValueChanged<List<RecipePhoto>> onChanged;

  int get _room => maxExtraPhotos - photos.length;

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    final List<XFile> files;
    if (source == ImageSource.camera) {
      final shot = await picker.pickImage(source: source, maxWidth: 1200, maxHeight: 1200, imageQuality: 85);
      files = [?shot];
    } else {
      files = await picker.pickMultiImage(maxWidth: 1200, maxHeight: 1200, imageQuality: 85);
    }
    if (files.isEmpty) return;
    onChanged([
      ...photos,
      for (final f in files.take(_room)) RecipePhoto(id: const Uuid().v4(), path: f.path),
    ]);
  }

  void _add(BuildContext context) {
    if (!supportsCamera) {
      _pick(ImageSource.gallery);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    Responsive.showAdaptiveSheet<void>(
      context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.takePhoto),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = context.appColors;
    const size = 92.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.morePhotosTitle,
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: c.textSecondary),
              ),
            ),
            if (photos.isNotEmpty)
              Text(
                l10n.morePhotosCount(photos.length, maxExtraPhotos),
                style: TextStyle(fontSize: 13.5, color: c.textTertiary),
              ),
          ],
        ),
        const SizedBox(height: Space.sm),
        SizedBox(
          height: size,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final (i, photo) in photos.indexed)
                Padding(
                  key: ValueKey(photo.id),
                  padding: const EdgeInsetsDirectional.only(end: Space.sm),
                  child: Stack(
                    children: [
                      Semantics(
                        image: true,
                        label: l10n.photoPosition(i + 1, photos.length),
                        child: ClipRRect(
                          borderRadius: Radii.lgAll,
                          child: RecipeImage.thumbnail(
                            imagePath: extraPhotoSource(photo),
                            width: size,
                            height: size,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: IconButton(
                          tooltip: l10n.removePhoto,
                          iconSize: 16,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(28, 28),
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(Icons.close),
                          onPressed: () => onChanged([
                            for (final p in photos)
                              if (p.id != photo.id) p,
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_room > 0)
                Clickable(
                  semanticLabel: l10n.addPhoto,
                  onTap: () => _add(context),
                  builder: (context, hovered) => Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: hovered ? c.selectedFill : c.fill,
                      borderRadius: Radii.lgAll,
                    ),
                    child: Icon(Icons.add_photo_alternate_outlined, color: c.accentText),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

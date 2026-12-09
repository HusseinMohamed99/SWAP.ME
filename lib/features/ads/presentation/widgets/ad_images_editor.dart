import 'dart:io';

import 'package:flutter/material.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/localization/app_localizations_x.dart';
import 'package:swap_me/core/network/cloudinary_image_service.dart';
import 'package:swap_me/core/theming/app_colors.dart';
import 'package:swap_me/core/theming/app_spacing.dart';
import 'package:swap_me/core/theming/app_text_styles.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';
import 'package:swap_me/core/widgets/images/app_network_image.dart';
import 'package:swap_me/features/ads/data/model/ad_image_item.dart';

/// Photo strip for adding/editing an ad: previews in order (first
/// is the cover), long-press drag to reorder, trash to remove, and
/// an add tile while under the per-ad cap. Purely presentational —
/// the owning view holds the [items] list and picks new files.
class AdImagesEditor extends StatelessWidget {
  const AdImagesEditor({
    super.key,
    required this.items,
    required this.onChanged,
    required this.onAdd,
    this.enabled = true,
  });

  final List<AdImageItem> items;
  final ValueChanged<List<AdImageItem>> onChanged;
  final VoidCallback onAdd;
  final bool enabled;

  static const double _tileSize = 92;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canAdd =
        enabled && items.length < CloudinaryImageService.maxImagesPerAd;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon(
              AppAssets.iconCamera,
              size: 20,
              color: context.colors.accent,
            ),
            Gaps.w8,
            Expanded(
              child: Text(
                l10n.adPhotos,
                style: context.textStyles.title,
              ),
            ),
            Text(
              '${items.length}/${CloudinaryImageService.maxImagesPerAd}',
              style: context.textStyles.caption
                  .copyWith(color: context.colors.muted),
            ),
          ],
        ),
        Gaps.h4,
        Text(
          l10n.adPhotosHint,
          style:
              context.textStyles.caption.copyWith(color: context.colors.muted),
        ),
        Gaps.h12,
        SizedBox(
          height: _tileSize,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length + (canAdd ? 1 : 0),
            separatorBuilder: (_, __) => Gaps.w12,
            itemBuilder: (context, index) {
              if (index == items.length) return _addTile(context);
              return _photoTile(context, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _addTile(BuildContext context) {
    return InkWell(
      onTap: onAdd,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: _tileSize,
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(
              AppAssets.iconUpload,
              size: 32,
              color: context.colors.secondary,
            ),
            Gaps.h4,
            Text(
              context.l10n.addPhoto,
              style: context.textStyles.caption
                  .copyWith(color: context.colors.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoTile(BuildContext context, int index) {
    final item = items[index];
    final tile = _tile(context, index, item);
    if (!enabled) return tile;
    return DragTarget<int>(
      onAcceptWithDetails: (details) {
        if (details.data != index) {
          onChanged(AdImageItem.moved(items, details.data, index));
        }
      },
      builder: (context, candidate, _) => LongPressDraggable<int>(
        data: index,
        feedback: Opacity(
          opacity: 0.85,
          child: Material(
            color: Colors.transparent,
            child: _tile(context, index, item, showActions: false),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: tile),
        child: tile,
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    int index,
    AdImageItem item, {
    bool showActions = true,
  }) {
    final l10n = context.l10n;
    return SizedBox(
      width: _tileSize,
      height: _tileSize,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: item.isExisting
                  ? AppNetworkImage(
                      imageUrl: item.existingUrl!,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(item.pickedFile!.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: context.colors.background,
                        alignment: Alignment.center,
                        child: AppIcon(
                          AppAssets.iconImage,
                          color: context.colors.muted,
                        ),
                      ),
                    ),
            ),
          ),
          if (index == 0)
            PositionedDirectional(
              start: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: context.colors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.coverPhoto,
                  style: context.textStyles.caption.copyWith(
                    color: context.colors.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (showActions && enabled)
            PositionedDirectional(
              end: 4,
              top: 4,
              child: Material(
                color: context.colors.surface.withValues(alpha: 0.92),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: l10n.removePhoto,
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                  onPressed: () => onChanged(
                    List.of(items)..removeAt(index),
                  ),
                  icon: AppIcon(
                    AppAssets.iconTrash,
                    size: 18,
                    color: context.colors.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

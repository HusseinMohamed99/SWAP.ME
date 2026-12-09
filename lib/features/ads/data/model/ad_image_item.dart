import 'package:image_picker/image_picker.dart';

/// One photo slot while adding/editing an ad: either an image that
/// already lives on Cloudinary ([existingUrl]) or a freshly picked
/// local file ([pickedFile]) that still has to upload. The list
/// order is the ad's photo order; the first item is the cover.
class AdImageItem {
  const AdImageItem.existing(this.existingUrl) : pickedFile = null;

  const AdImageItem.picked(this.pickedFile) : existingUrl = null;

  final String? existingUrl;
  final XFile? pickedFile;

  bool get isExisting => existingUrl != null;

  /// Stable identity for list keys/reordering.
  String get key => existingUrl ?? pickedFile!.path;

  /// Trims [items] to the per-ad cap, keeping the earliest photos.
  static List<AdImageItem> capped(List<AdImageItem> items, int max) =>
      items.length <= max ? List.of(items) : items.sublist(0, max);

  /// Moves the item at [from] to [to] (both clamped), returning a
  /// new list; the original is untouched.
  static List<AdImageItem> moved(
    List<AdImageItem> items,
    int from,
    int to,
  ) {
    if (items.isEmpty) return List.of(items);
    final result = List.of(items);
    final item = result.removeAt(from.clamp(0, result.length - 1));
    result.insert(to.clamp(0, result.length), item);
    return result;
  }
}

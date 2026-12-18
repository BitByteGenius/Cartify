import 'package:cached_network_image/cached_network_image.dart';
import 'package:cartify/features/shop/controllers/wishlist_controller.dart';
import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/models/wishlist_model.dart';
import 'package:cartify/features/shop/screens/wishlist/widgets/wishlist_theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const List<String> _kCollectionIconKeys = [
  'favorite',
  'kitchen',
  'breakfast_dining',
  'eco',
  'local_cafe',
  'cookie',
];

const List<Color> _kCollectionAccentSwatches = [
  Color(0xFF0C831F),
  Color(0xFF1D4ED8),
  Color(0xFFD97706),
  Color(0xFF0D9488),
  Color(0xFFC2410C),
  Color(0xFF7C3AED),
];

/// Create or Rename a custom Smart Shopping List collection.
Future<void> showCreateOrRenameListSheet(
  BuildContext context, {
  required WishlistController controller,
  required WishlistThemeTokens tokens,
  WishlistCollectionModel? existing,
}) async {
  final labels = controller.uiLabels.value;
  final textCtrl = TextEditingController(text: existing?.name ?? '');
  var selectedIcon = existing?.iconKey ?? _kCollectionIconKeys.first;
  var selectedColor = existing?.accentColor ?? _kCollectionAccentSwatches.first;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          final viewInsets = MediaQuery.viewInsetsOf(ctx).bottom;
          return SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 12, 18, 18 + viewInsets),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.hairline,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    existing != null
                        ? labels.renameListTitle
                        : labels.createListTitle,
                    style: TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: tokens.heading,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('wishlist_list_name_input'),
                    controller: textCtrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    style: TextStyle(
                      color: tokens.heading,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: labels.listNameHint,
                      hintStyle: TextStyle(color: tokens.muted, fontSize: 13.5),
                      filled: true,
                      fillColor: tokens.softSurface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: tokens.hairline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: tokens.hairline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: tokens.accent, width: 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final iconKey in _kCollectionIconKeys)
                        GestureDetector(
                          onTap: () =>
                              setSheetState(() => selectedIcon = iconKey),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: selectedIcon == iconKey
                                  ? selectedColor.withValues(alpha: 0.16)
                                  : tokens.softSurface,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: selectedIcon == iconKey
                                    ? selectedColor
                                    : tokens.hairline,
                                width: selectedIcon == iconKey ? 1.4 : 0.9,
                              ),
                            ),
                            child: Icon(
                              resolveAppIconKey(iconKey),
                              size: 19,
                              color: selectedIcon == iconKey
                                  ? selectedColor
                                  : tokens.body,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final swatch in _kCollectionAccentSwatches)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: GestureDetector(
                            onTap: () =>
                                setSheetState(() => selectedColor = swatch),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectedColor == swatch
                                      ? tokens.heading
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: selectedColor == swatch
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      key: const Key('wishlist_save_list_btn'),
                      onPressed: () async {
                        final name = textCtrl.text.trim();
                        if (name.isEmpty) return;
                        Navigator.of(sheetCtx).pop();
                        if (existing != null) {
                          await controller.renameCollection(
                            collectionId: existing.id,
                            name: name,
                            iconKey: selectedIcon,
                            accentColor: selectedColor,
                          );
                        } else {
                          await controller.createCollection(
                            name: name,
                            iconKey: selectedIcon,
                            accentColor: selectedColor,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tokens.accent,
                        foregroundColor: tokens.onAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        labels.saveListLabel,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  textCtrl.dispose();
}

/// Long-press context sheet for custom (non-system) collections.
Future<void> showCollectionActionsSheet(
  BuildContext context, {
  required WishlistController controller,
  required WishlistThemeTokens tokens,
  required WishlistCollectionModel collection,
}) async {
  final labels = controller.uiLabels.value;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                collection.name,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: tokens.heading,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                key: const Key('wishlist_col_rename_action'),
                leading: Icon(Icons.edit_outlined, color: tokens.heading),
                title: Text(
                  labels.renameLabel,
                  style: TextStyle(
                    color: tokens.heading,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  showCreateOrRenameListSheet(
                    context,
                    controller: controller,
                    tokens: tokens,
                    existing: collection,
                  );
                },
              ),
              ListTile(
                key: const Key('wishlist_col_share_action'),
                leading: Icon(Icons.share_outlined, color: tokens.heading),
                title: Text(
                  labels.shareListLabel,
                  style: TextStyle(
                    color: tokens.heading,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  Clipboard.setData(
                    ClipboardData(
                      text:
                          'OjiKart List "${collection.name}" (${collection.itemCount} items) — https://ojikart.app/lists/${collection.id}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${collection.name} link copied'),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
              ListTile(
                key: const Key('wishlist_col_delete_action'),
                leading: Icon(Icons.delete_outline_rounded, color: tokens.dangerFg),
                title: Text(
                  labels.deleteListLabel,
                  style: TextStyle(
                    color: tokens.dangerFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  await controller.deleteCollection(collection.id);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Quick Variant / Pack Size picker bottom sheet.
Future<void> showQuickVariantPickerSheet(
  BuildContext context, {
  required WishlistItemModel item,
  required WishlistController controller,
  required WishlistThemeTokens tokens,
}) async {
  final labels = controller.uiLabels.value;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                labels.chooseVariantTitle,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: tokens.heading,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, color: tokens.muted),
              ),
              const SizedBox(height: 12),
              for (final v in item.variants) ...[
                Builder(
                  builder: (_) {
                    final selected =
                        v.variantId == item.selectedVariant.variantId;
                    return InkWell(
                      key: Key('wishlist_variant_opt_${v.variantId}'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.switchItemVariant(item.productId, v);
                        Navigator.of(sheetCtx).pop();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? tokens.tintWash
                              : tokens.softSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? tokens.accent : tokens.hairline,
                            width: selected ? 1.4 : 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.label,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.heading,
                                    ),
                                  ),
                                  if (v.unitSalePriceLabel.isNotEmpty)
                                    Text(
                                      v.unitSalePriceLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: tokens.muted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  v.formattedPrice,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: tokens.heading,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (v.showMrp)
                                  Text(
                                    v.formattedMrp,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.muted,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              selected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: selected ? tokens.accent : tokens.muted,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

/// Move one or more saved items into custom collections.
Future<void> showMoveToListSheet(
  BuildContext context, {
  required WishlistController controller,
  required WishlistThemeTokens tokens,
  required List<String> productIds,
  List<String> initialCollectionIds = const ['all'],
}) async {
  final labels = controller.uiLabels.value;
  final customCols = controller.collections
      .where((c) => !c.isSystem)
      .toList(growable: false);
  final selectedIds = initialCollectionIds.where((id) => id != 'all').toSet();

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.hairline,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    labels.moveToListLabel,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: tokens.heading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final col in customCols)
                    CheckboxListTile(
                      value: selectedIds.contains(col.id),
                      activeColor: tokens.accent,
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        resolveAppIconKey(col.iconKey),
                        color: col.accentColor,
                      ),
                      title: Text(
                        col.name,
                        style: TextStyle(
                          color: tokens.heading,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onChanged: (checked) {
                        setSheetState(() {
                          if (checked == true) {
                            selectedIds.add(col.id);
                          } else {
                            selectedIds.remove(col.id);
                          }
                        });
                      },
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(sheetCtx).pop();
                        await controller.moveItemsToCollections(
                          productIds: productIds,
                          targetCollectionIds: selectedIds.toList(),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tokens.accent,
                        foregroundColor: tokens.onAccent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        labels.saveListLabel,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Add/Edit quick reminder note on a saved wishlist item.
Future<void> showAddNoteSheet(
  BuildContext context, {
  required WishlistItemModel item,
  required WishlistController controller,
  required WishlistThemeTokens tokens,
}) async {
  final labels = controller.uiLabels.value;
  final noteCtrl = TextEditingController(text: item.optionalNote);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      final viewInsets = MediaQuery.viewInsetsOf(sheetCtx).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + viewInsets),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                labels.addNoteLabel,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: tokens.heading,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                autofocus: true,
                maxLines: 2,
                style: TextStyle(color: tokens.heading, fontSize: 14),
                decoration: InputDecoration(
                  hintText: labels.noteHint,
                  hintStyle: TextStyle(color: tokens.muted, fontSize: 13),
                  filled: true,
                  fillColor: tokens.softSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: tokens.hairline),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    controller.updateItemNote(item.productId, noteCtrl.text);
                    Navigator.of(sheetCtx).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tokens.accent,
                    foregroundColor: tokens.onAccent,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    labels.saveNoteLabel,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  noteCtrl.dispose();
}

/// Compact Sort Bottom Sheet with radio selection.
Future<void> showWishlistSortSheet(
  BuildContext context, {
  required WishlistController controller,
  required WishlistThemeTokens tokens,
}) async {
  final labels = controller.uiLabels.value;
  final options = controller.sortOptions;
  final activeKey = controller.activeSortKey.value;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                labels.sortLabel,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: tokens.heading,
                ),
              ),
              const SizedBox(height: 8),
              for (final opt in options)
                InkWell(
                  key: Key('wishlist_sort_opt_${opt.key}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    controller.selectSortKey(opt.key);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _sortIconForKey(opt.iconKey),
                          size: 19,
                          color: opt.key == activeKey
                              ? tokens.accent
                              : tokens.muted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                opt.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: opt.key == activeKey
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: opt.key == activeKey
                                      ? tokens.accent
                                      : tokens.heading,
                                ),
                              ),
                              if (opt.subtitle.isNotEmpty)
                                Text(
                                  opt.subtitle,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: tokens.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          opt.key == activeKey
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 20,
                          color:
                              opt.key == activeKey ? tokens.accent : tokens.muted,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Swap out-of-stock item with an in-stock alternative.
Future<void> showSwapAlternativesSheet(
  BuildContext context, {
  required WishlistItemModel oosItem,
  required WishlistController controller,
  required WishlistThemeTokens tokens,
}) async {
  final labels = controller.uiLabels.value;
  final alts = await controller.loadSwapAlternatives(oosItem);
  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: tokens.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                labels.swapTitle,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: tokens.heading,
                ),
              ),
              const SizedBox(height: 10),
              for (final alt in alts)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tokens.softSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: tokens.hairline, width: 0.8),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 52,
                          height: 52,
                          child: alt.activeImage.startsWith('http')
                              ? CachedNetworkImage(
                                  imageUrl: alt.activeImage,
                                  fit: BoxFit.cover,
                                  memCacheWidth: 120,
                                  memCacheHeight: 120,
                                  fadeInDuration: Duration.zero,
                                )
                              : Icon(Icons.eco_rounded, color: tokens.accent),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alt.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.heading,
                              ),
                            ),
                            Text(
                              '${alt.selectedVariant.label} • ${alt.selectedVariant.formattedPrice}',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          Navigator.of(sheetCtx).pop();
                          await controller.swapOutOfStockItem(
                            oldItem: oosItem,
                            replacement: alt,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: tokens.accent,
                          foregroundColor: tokens.onAccent,
                          elevation: 0,
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: Text(
                          labels.swapLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

IconData _sortIconForKey(String key) {
  switch (key) {
    case 'arrow_up':
      return Icons.north_rounded;
    case 'arrow_down':
      return Icons.south_rounded;
    case 'trending_down':
      return Icons.trending_down_rounded;
    case 'percent':
      return Icons.percent_rounded;
    case 'star':
      return Icons.star_outline_rounded;
    default:
      return Icons.schedule_rounded;
  }
}

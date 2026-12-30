import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
import 'package:cartify/features/shop/models/location_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class LocationPickerSheet extends StatefulWidget {
  const LocationPickerSheet({super.key, required this.controller});

  final LocationController controller;

  static Future<void> show(
    BuildContext context,
    LocationController controller,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationPickerSheet(controller: controller),
    );
  }

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  late String _selectedType;
  late final TextEditingController _searchController;
  String? _waitlistFeedback;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.controller.selectedLocationType.value;
    _searchController = TextEditingController();
    widget.controller.searchCities('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Office':
        return Iconsax.building;
      case 'Other':
        return Iconsax.location;
      default:
        return Iconsax.home_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final cfg = AppConfigController.orRegister.config.value;
    final locCfg = widget.controller.locationConfig.value;
    final types = widget.controller.availableLocationTypes.isNotEmpty
        ? widget.controller.availableLocationTypes.toList()
        : cfg.locationTypes;

    final sheetTitle =
        locCfg.sheetTitle.isNotEmpty ? locCfg.sheetTitle : cfg.locationSheetTitle;
    final sheetSubtitle = locCfg.sheetSubtitle.isNotEmpty
        ? locCfg.sheetSubtitle
        : cfg.locationSheetSubtitle;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: ext.cardBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ext.hairline,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  sheetTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ext.heading,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  sheetSubtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ext.body,
                      ),
                ),
                const SizedBox(height: 14),
                // Live authoritative serviceability verdict strip (surgical Obx)
                Obx(() {
                  final verdict = widget.controller.serviceability.value;
                  final offline = widget.controller.isOfflineRevalidation.value;
                  if (offline) {
                    return _StatusStrip(
                      bg: ext.warningTint,
                      fg: ext.heading,
                      icon: Icons.wifi_off_rounded,
                      message: locCfg.offlineRetryMessage.isNotEmpty
                          ? locCfg.offlineRetryMessage
                          : (verdict?.message ?? ''),
                    );
                  }
                  if (verdict == null || verdict.message.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return _StatusStrip(
                    bg: verdict.serviceable ? ext.successTint : ext.warningTint,
                    fg: ext.heading,
                    icon: verdict.serviceable
                        ? Icons.check_circle_outline_rounded
                        : Icons.info_outline_rounded,
                    message: verdict.message,
                  );
                }),
                const SizedBox(height: 12),
                // Option 1: GPS Auto-Detect
                Obx(() {
                  final loading = widget.controller.isFetchingLocation.value;
                  final deniedForever =
                      widget.controller.permissionDeniedForever.value;
                  final serviceOff =
                      widget.controller.locationServiceDisabled.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: loading
                            ? null
                            : () async {
                                await widget.controller
                                    .fetchCurrentLocation(promptPermission: true);
                                if (mounted &&
                                    widget.controller.isServiceable) {
                                  // Keep sheet open only when user needs feedback
                                }
                              },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                          side: BorderSide(color: ext.accent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: loading
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ext.accent,
                                ),
                              )
                            : Icon(
                                Icons.my_location_rounded,
                                size: 18,
                                color: ext.accent,
                              ),
                        label: Text(
                          loading
                              ? (locCfg.gpsDetectingLabel.isNotEmpty
                                  ? locCfg.gpsDetectingLabel
                                  : cfg.detectingGpsLabel)
                              : (locCfg.gpsButtonLabel.isNotEmpty
                                  ? locCfg.gpsButtonLabel
                                  : cfg.useCurrentGpsLabel),
                          style: TextStyle(color: ext.accessiblePrimary),
                        ),
                      ),
                      if (deniedForever || serviceOff) ...[
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: () {
                            if (serviceOff) {
                              widget.controller.openLocationSettingsAndRecheck();
                            } else {
                              widget.controller.openAppSettingsAndRecheck();
                            }
                          },
                          icon: const Icon(Icons.settings_outlined, size: 16),
                          label: Text(
                            locCfg.openSettingsLabel.isNotEmpty
                                ? locCfg.openSettingsLabel
                                : 'Open Settings',
                          ),
                        ),
                      ],
                    ],
                  );
                }),
                const SizedBox(height: 14),
                // Option 2: Manual City / Town Search
                TextField(
                  controller: _searchController,
                  onChanged: widget.controller.searchCitiesDebounced,
                  decoration: InputDecoration(
                    hintText: locCfg.manualSearchHint.isNotEmpty
                        ? locCfg.manualSearchHint
                        : cfg.addressFieldHint,
                    prefixIcon: const Icon(Iconsax.search_normal_1, size: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final searching = widget.controller.isSearchingCities.value;
                  final results = widget.controller.citySearchResults;
                  if (searching && results.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }
                  if (results.isEmpty &&
                      _searchController.text.trim().isNotEmpty) {
                    final query = _searchController.text.trim();
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: ext.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ext.hairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _waitlistFeedback ??
                                locCfg.cityNotListedMessage,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: ext.body),
                          ),
                          if (locCfg.enableWaitlist) ...[
                            const SizedBox(height: 10),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: ext.accent,
                                foregroundColor: ext.onAccent,
                              ),
                              onPressed: widget
                                      .controller.isSubmittingWaitlist.value
                                  ? null
                                  : () async {
                                      final msg = await widget.controller
                                          .submitWaitlist(
                                        searchedCityText: query,
                                        source: 'manual',
                                      );
                                      if (mounted && msg != null) {
                                        setState(
                                          () => _waitlistFeedback = msg,
                                        );
                                      }
                                    },
                              child: Text(
                                locCfg.waitlistButtonLabel.isNotEmpty
                                    ? locCfg.waitlistButtonLabel
                                    : 'Notify me',
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: results.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: ext.hairline),
                      itemBuilder: (_, idx) {
                        final city = results[idx];
                        return ListTile(
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          leading: Icon(
                            city.isActive
                                ? Iconsax.location_tick
                                : Iconsax.clock,
                            size: 18,
                            color: city.isActive ? ext.accent : ext.muted,
                          ),
                          title: Text(
                            city.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: ext.heading,
                                ),
                          ),
                          subtitle: Text(
                            [
                              city.state,
                              if (city.tagline.isNotEmpty) city.tagline,
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: ext.muted),
                          ),
                          trailing: city.isActive
                              ? null
                              : Text(
                                  city.status.replaceAll('_', ' '),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: ext.muted),
                                ),
                          onTap: () async {
                            final verdict =
                                await widget.controller.selectManualCity(
                              cityId: city.id,
                              cityName: city.name,
                              state: city.state,
                            );
                            if (context.mounted &&
                                verdict != null &&
                                verdict.code ==
                                    ServiceabilityCode.serviceable) {
                              Navigator.of(context).pop();
                            }
                          },
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 14),
                if (types.isNotEmpty) ...[
                  Text(
                    cfg.saveAsLabel,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: ext.heading,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: types.map((type) {
                      final selected = _selectedType == type;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: type != types.last ? 8 : 0,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              setState(() => _selectedType = type);
                              widget.controller.setLocationType(type);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? ext.successTint
                                    : ext.surfaceSubtle,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected ? ext.accent : ext.hairline,
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _iconForType(type),
                                    size: 16,
                                    color: selected
                                        ? ext.accessiblePrimary
                                        : ext.muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    type,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: selected
                                              ? ext.accessiblePrimary
                                              : ext.heading,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: ext.accent,
                      foregroundColor: ext.onAccent,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(cfg.confirmLocationLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({
    required this.bg,
    required this.fg,
    required this.icon,
    required this.message,
  });

  final Color bg;
  final Color fg;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: fg, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

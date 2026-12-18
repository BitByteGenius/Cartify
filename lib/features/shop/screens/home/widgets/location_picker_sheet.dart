import 'package:cartify/core/theme/app_colors.dart';
import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/controllers/location_controller.dart';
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
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.controller.selectedLocationType.value;
    _addressController = TextEditingController(
      text: widget.controller.currentAddress.value.startsWith('Fetching') ||
              widget.controller.currentAddress.value.startsWith('Tap to allow')
          ? ''
          : widget.controller.currentAddress.value,
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? AppColors.darkSurface : AppColors.surface;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final cfg = AppConfigController.orRegister.config.value;
    final types = widget.controller.availableLocationTypes.isNotEmpty
        ? widget.controller.availableLocationTypes.toList()
        : cfg.locationTypes;
    final sheetTitle = cfg.locationSheetTitle;
    final sheetSubtitle = cfg.locationSheetSubtitle;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                sheetTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                sheetSubtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColors.darkBody : AppColors.body,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                cfg.saveAsLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 10),
              Row(
                children: types.map((type) {
                  final selected = _selectedType == type;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: type != types.last
                            ? 10
                            : 0,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          setState(() => _selectedType = type);
                          widget.controller.setLocationType(type);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : (isDark
                                    ? AppColors.darkSurfaceVariant
                                    : AppColors.surfaceVariant),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.border),
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _iconForType(type),
                                size: 17,
                                color: selected
                                    ? AppColors.primary
                                    : (isDark
                                        ? AppColors.darkBody
                                        : AppColors.body),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                type,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                      color: selected
                                          ? AppColors.primary
                                          : (isDark
                                              ? AppColors.darkHeading
                                              : AppColors.heading),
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
              const SizedBox(height: 16),
              Obx(() {
                final loading = widget.controller.isFetchingLocation.value;
                return OutlinedButton.icon(
                  onPressed: loading
                      ? null
                      : () async {
                          await widget.controller
                              .fetchCurrentLocation(promptPermission: true);
                          if (mounted) {
                            _addressController.text =
                                widget.controller.currentAddress.value;
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, size: 18),
                  label: Text(
                    loading ? cfg.detectingGpsLabel : cfg.useCurrentGpsLabel,
                  ),
                );
              }),
              const SizedBox(height: 14),
              TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  labelText: cfg.addressFieldLabel,
                  hintText: cfg.addressFieldHint,
                  prefixIcon: const Icon(Iconsax.location),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    widget.controller.setManualLocation(
                      type: _selectedType,
                      address: _addressController.text.isEmpty
                          ? widget.controller.currentAddress.value
                          : _addressController.text,
                    );
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(cfg.confirmLocationLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

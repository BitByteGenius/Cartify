import 'package:cartify/features/shop/controllers/app_config_controller.dart';
import 'package:cartify/features/shop/models/category_listing_models.dart';
import 'package:flutter/material.dart';

/// Exact Blinkit-style 2-pane Filters & Sort modal bottom sheet with floating
/// circular dark close button (`×`), real-time cross-filter search, 9 filter tabs,
/// green Sort By radios & multi-select checkboxes, and sticky Clear / Apply bar.
class FiltersSortBottomSheet extends StatefulWidget {
  const FiltersSortBottomSheet({
    super.key,
    required this.initialState,
    required this.metadata,
    this.initialTab = FilterCategoryTab.sortBy,
    this.brandMode = false,
  });

  final FilterState initialState;
  final CategoryFiltersMetadata metadata;
  final FilterCategoryTab initialTab;
  final bool brandMode;

  static Future<FilterState?> show(
    BuildContext context, {
    required FilterState initialState,
    required CategoryFiltersMetadata metadata,
    FilterCategoryTab initialTab = FilterCategoryTab.sortBy,
    bool brandMode = false,
  }) {
    return showModalBottomSheet<FilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (_) => FiltersSortBottomSheet(
        initialState: initialState,
        metadata: metadata,
        initialTab: initialTab,
        brandMode: brandMode,
      ),
    );
  }

  @override
  State<FiltersSortBottomSheet> createState() => _FiltersSortBottomSheetState();
}

class _FiltersSortBottomSheetState extends State<FiltersSortBottomSheet> {
  static const Color _green = Color(0xFF0C831F);
  static const Color _lightGreenBg = Color(0xFFEDF8F0);
  static const Color _titleColor = Color(0xFF111827);
  static const Color _borderColor = Color(0xFFE5E7EB);

  late FilterCategoryTab _activeTab;
  late FilterState _draftState;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _activeTab = (widget.brandMode && widget.initialTab == FilterCategoryTab.brand)
        ? FilterCategoryTab.sortBy
        : widget.initialTab;
    _draftState = widget.initialState;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconForSortOption(SortOption option) {
    switch (option) {
      case SortOption.relevance:
        return Icons.star_outline_rounded;
      case SortOption.priceLowToHigh:
        return Icons.north_rounded;
      case SortOption.priceHighToLow:
        return Icons.south_rounded;
      case SortOption.ratingHighToLow:
        return Icons.hotel_class_outlined;
      case SortOption.discountHighToLow:
        return Icons.percent_rounded;
      case SortOption.pricePer100gLowToHigh:
        return Icons.trending_up_rounded;
    }
  }

  int _selectedCountForTab(FilterCategoryTab tab) {
    if (tab == FilterCategoryTab.sortBy) {
      return _draftState.sortBy == SortOption.relevance ? 0 : 1;
    }
    return _draftState.selectedValuesForTab(tab).length;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final sheetHeight = (screenHeight * 0.72).clamp(430.0, screenHeight * 0.85);
    final hasChanges = _draftState != widget.initialState;
    final canClear = !_draftState.isDefault;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Floating circular dark close ('x') button centered above modal
          GestureDetector(
            key: const Key('filters_modal_close_btn'),
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF1F2937),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x3D000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Main white rounded bottom sheet
          Container(
            key: const Key('filters_modal_sheet'),
            height: sheetHeight,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header + Filter Search Field
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConfigController.orRegister.config.value.filtersTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _titleColor,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _borderColor, width: 1.0),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: _titleColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                key: const Key('filters_search_input'),
                                controller: _searchController,
                                onChanged: (val) =>
                                    setState(() => _searchQuery = val.trim()),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: _titleColor,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  fillColor: Colors.transparent,
                                  hintText: AppConfigController
                                      .orRegister.config.value.searchFiltersHint,
                                  hintStyle: const TextStyle(
                                    fontSize: 14.5,
                                    color: Color(0xFF6B7280),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                            if (_searchQuery.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),

                // 2-Pane Split Filter Body (~30% Left Rail | ~70% Right Options)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left Filter Category Rail
                      Container(
                        width: 112,
                        decoration: const BoxDecoration(
                          border: Border(
                            right: BorderSide(
                              color: Color(0xFFF1F5F9),
                              width: 1,
                            ),
                          ),
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              for (final tab in widget.metadata.availableTabs)
                                if (!widget.brandMode ||
                                    tab != FilterCategoryTab.brand)
                                  _buildLeftFilterTab(tab),
                            ],
                          ),
                        ),
                      ),

                      // Right Options Pane
                      Expanded(
                        child: _activeTab == FilterCategoryTab.sortBy
                            ? _buildSortOptionsList()
                            : _buildMultiSelectFacetList(_activeTab),
                      ),
                    ],
                  ),
                ),

                // Sticky Bottom Action Bar
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: _borderColor, width: 1),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              key: const Key('filters_clear_btn'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  _draftState = FilterState.empty;
                                });
                              },
                              child: Container(
                                height: 46,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _green,
                                    width: 1.15,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    AppConfigController
                                        .orRegister.config.value.clearFilterLabel,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: canClear
                                          ? _green
                                          : const Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              key: const Key('filters_apply_btn'),
                              behavior: HitTestBehavior.opaque,
                              onTap: hasChanges
                                  ? () => Navigator.of(context).pop(_draftState)
                                  : null,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                height: 46,
                                decoration: BoxDecoration(
                                  color: hasChanges
                                      ? _green
                                      : const Color(0xFFD1D5DB),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    AppConfigController
                                        .orRegister.config.value.applyLabel,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftFilterTab(FilterCategoryTab tab) {
    final selected = tab == _activeTab;
    final count = _selectedCountForTab(tab);

    return GestureDetector(
      key: Key('filter_tab_${tab.name}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _activeTab = tab),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? _lightGreenBg : Colors.white,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tab.title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? _green : const Color(0xFF374151),
                        height: 1.25,
                      ),
                    ),
                  ),
                  if (count > 0 && tab != FilterCategoryTab.sortBy)
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: _green,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                right: 0,
                top: 4,
                bottom: 4,
                child: Container(
                  width: 3.5,
                  decoration: const BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(4),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOptionsList() {
    final queryLower = _searchQuery.toLowerCase();
    final filteredOptions = SortOption.values.where((opt) {
      if (queryLower.isEmpty) return true;
      return opt.label.toLowerCase().contains(queryLower);
    }).toList();

    if (filteredOptions.isEmpty) {
      return _emptyFilterSearchPlaceholder();
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filteredOptions.length,
      separatorBuilder: (_, idx) {
        if (idx == filteredOptions.length - 2) {
          return const Divider(
            height: 12,
            thickness: 1,
            indent: 14,
            endIndent: 14,
            color: Color(0xFFF1F5F9),
          );
        }
        return const SizedBox(height: 2);
      },
      itemBuilder: (_, idx) {
        final option = filteredOptions[idx];
        final isSelected = _draftState.sortBy == option;

        return InkWell(
          key: Key('sort_option_${option.apiValue}'),
          onTap: () => setState(() => _draftState = _draftState.withSort(option)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F5F7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      _iconForSortOption(option),
                      size: 19,
                      color: const Color(0xFF374151),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: _titleColor,
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 21,
                  height: 21,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _green, width: 1.9),
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: const BoxDecoration(
                              color: _green,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMultiSelectFacetList(FilterCategoryTab tab) {
    final queryLower = _searchQuery.toLowerCase();
    final allOptions = widget.metadata.optionsForTab(tab);
    final filtered = allOptions.where((opt) {
      if (queryLower.isEmpty) return true;
      return opt.label.toLowerCase().contains(queryLower);
    }).toList();

    if (filtered.isEmpty) {
      return _emptyFilterSearchPlaceholder();
    }

    final selectedSet = _draftState.selectedValuesForTab(tab);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filtered.length,
      itemBuilder: (_, idx) {
        final option = filtered[idx];
        final isChecked = selectedSet.contains(option.value);

        return InkWell(
          key: Key('facet_option_${tab.name}_${option.value}'),
          onTap: () {
            setState(() {
              _draftState = _draftState.withToggledOption(tab, option.value);
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isChecked ? _green : Colors.white,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: isChecked ? _green : const Color(0xFF9CA3AF),
                      width: 1.6,
                    ),
                  ),
                  child: isChecked
                      ? const Center(
                          child: Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          isChecked ? FontWeight.w600 : FontWeight.w500,
                      color: _titleColor,
                    ),
                  ),
                ),
                if (option.count > 0)
                  Text(
                    '(${option.count})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9CA3AF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyFilterSearchPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          AppConfigController.orRegister.config.value.noMatchingFiltersText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

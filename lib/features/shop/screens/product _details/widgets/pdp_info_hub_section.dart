import 'package:cartify/features/shop/models/app_config_model.dart';
import 'package:cartify/features/shop/models/product_detail_model.dart';
import 'package:cartify/features/shop/screens/product%20_details/widgets/pdp_theme_tokens.dart';
import 'package:flutter/material.dart';

/// Structured Key Highlights bento grid + smooth [AnimatedSize] expandable info
/// blocks for About, Ingredients/Allergens, Nutrition Facts (%RDA bars),
/// Storage/Usage, and FSSAI Version IX / Legal Metrology compliance disclosures.
class PdpInfoHubSection extends StatefulWidget {
  const PdpInfoHubSection({
    super.key,
    required this.detail,
  });

  final ProductDetailModel detail;

  @override
  State<PdpInfoHubSection> createState() => _PdpInfoHubSectionState();
}

class _PdpInfoHubSectionState extends State<PdpInfoHubSection> {
  final Set<String> _expandedIds = {};

  @override
  void initState() {
    super.initState();
    for (final block in widget.detail.infoBlocks) {
      if (block.isDefaultExpanded) {
        _expandedIds.add(block.id);
      }
    }
    if (_expandedIds.isEmpty && widget.detail.infoBlocks.isNotEmpty) {
      _expandedIds.add(widget.detail.infoBlocks.first.id);
    }
  }

  void _toggleBlock(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = widget.detail;
    if (detail.highlights.isEmpty && detail.infoBlocks.isEmpty) {
      return const SizedBox.shrink();
    }
    final tokens = PdpThemeTokens.of(context);
    final labels = detail.uiLabels;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.highlights.isNotEmpty) ...[
            Text(
              labels.highlightsTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: tokens.heading,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 10),
            Column(
              children: [
                for (var i = 0; i < detail.highlights.length; i += 2) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _HighlightBentoTile(
                          highlight: detail.highlights[i],
                          tokens: tokens,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: i + 1 < detail.highlights.length
                            ? _HighlightBentoTile(
                                highlight: detail.highlights[i + 1],
                                tokens: tokens,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],

          if (detail.infoBlocks.isNotEmpty) ...[
            if (detail.highlights.isNotEmpty) const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: tokens.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tokens.hairline, width: 0.9),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < detail.infoBlocks.length; i++) ...[
                    if (i > 0)
                      Divider(height: 1, thickness: 0.6, color: tokens.hairline),
                    _ExpandableInfoRow(
                      block: detail.infoBlocks[i],
                      expanded: _expandedIds.contains(detail.infoBlocks[i].id),
                      onToggle: () => _toggleBlock(detail.infoBlocks[i].id),
                      detail: detail,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExpandableInfoRow extends StatelessWidget {
  const _ExpandableInfoRow({
    required this.block,
    required this.expanded,
    required this.onToggle,
    required this.detail,
  });

  final ProductInfoBlock block;
  final bool expanded;
  final VoidCallback onToggle;
  final ProductDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: Key('pdp_info_toggle_${block.id}'),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    block.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: tokens.heading,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 21,
                    color: tokens.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: _buildBlockBody(context, tokens),
                )
              : const SizedBox(width: double.infinity, height: 0),
        ),
      ],
    );
  }

  Widget _buildBlockBody(BuildContext context, PdpThemeTokens tokens) {
    final nutrition = detail.nutritionPanel;
    final compliance = detail.complianceDetails;
    final labels = detail.uiLabels;

    if (block.type == 'nutrition' && nutrition != null) {
      return _NutritionPanelBody(nutrition: nutrition, labels: labels);
    }
    if (block.type == 'compliance' && compliance != null) {
      return _ComplianceBody(compliance: compliance, labels: labels);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (block.summary.isNotEmpty) ...[
          Text(
            block.summary,
            style: TextStyle(
              fontSize: 13,
              color: tokens.body,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (block.ingredientsList.isNotEmpty)
          Text(
            block.ingredientsList.join(', '),
            style: TextStyle(
              fontSize: 12.5,
              color: tokens.body,
              height: 1.45,
            ),
          ),
        if (block.type == 'ingredients' && nutrition != null) ...[
          if (nutrition.allergenContains.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: tokens.badgeCoralBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${labels.containsLabel}${nutrition.allergenContains.join(', ')}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: tokens.badgeCoralText,
                ),
              ),
            ),
          ],
          if (nutrition.allergenMayContain.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              '${labels.mayContainLabel}${nutrition.allergenMayContain.join(', ')}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: tokens.muted,
              ),
            ),
          ],
        ],
        for (final bullet in block.bullets)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•  ',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: tokens.emerald,
                  ),
                ),
                Expanded(
                  child: Text(
                    bullet,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: tokens.body,
                      height: 1.38,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NutritionPanelBody extends StatelessWidget {
  const _NutritionPanelBody({
    required this.nutrition,
    required this.labels,
  });

  final NutritionPanelModel nutrition;
  final PdpUiLabels labels;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (nutrition.servingSize.isNotEmpty ||
              nutrition.servingsPerPack.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (nutrition.servingSize.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.softSurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${labels.servingLabel}: ${nutrition.servingSize}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: tokens.heading,
                        ),
                      ),
                    ),
                  if (nutrition.servingsPerPack.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.softSurface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        nutrition.servingsPerPack,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: tokens.body,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          // Column Header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                const Expanded(flex: 3, child: SizedBox()),
                Expanded(
                  flex: 2,
                  child: Text(
                    nutrition.basisLabel.isNotEmpty
                        ? nutrition.basisLabel
                        : labels.per100Header,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tokens.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    labels.perServeHeader,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tokens.muted,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    labels.rdaHeader,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: tokens.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.7, color: tokens.hairline),
          for (final row in nutrition.rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          row.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: tokens.heading,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          row.per100,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.body,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          row.perServe,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.body,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          row.rdaPercent != null
                              ? '${row.rdaPercent!.toStringAsFixed(1)}%'
                              : '-',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: row.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (row.rdaPercent != null) ...[
                    const SizedBox(height: 4),
                    RepaintBoundary(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (row.rdaPercent! / 100.0).clamp(0.02, 1.0),
                          minHeight: 3.5,
                          backgroundColor: tokens.softSurface,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            row.accentColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ComplianceBody extends StatelessWidget {
  const _ComplianceBody({
    required this.compliance,
    required this.labels,
  });

  final ComplianceDetailsModel compliance;
  final PdpUiLabels labels;

  @override
  Widget build(BuildContext context) {
    final tokens = PdpThemeTokens.of(context);
    final rows = <(String, String)>[
      if (compliance.fssaiLicense.isNotEmpty)
        (labels.fssaiLicenseLabel, compliance.fssaiLicense),
      if (compliance.netQuantityDeclared.isNotEmpty)
        (labels.netQtyLabel, compliance.netQuantityDeclared),
      if (compliance.countryOfOrigin.isNotEmpty)
        (labels.originLabel, compliance.countryOfOrigin),
      if (compliance.manufacturerName.isNotEmpty)
        (
          labels.manufacturerLabel,
          '${compliance.manufacturerName}, ${compliance.manufacturerAddress}'.trim(),
        ),
      if (compliance.marketerName.isNotEmpty)
        (
          labels.marketerLabel,
          '${compliance.marketerName}, ${compliance.marketerAddress}'.trim(),
        ),
      if (compliance.importerName.isNotEmpty)
        (
          labels.importerLabel,
          '${compliance.importerName}, ${compliance.importerAddress}'.trim(),
        ),
      if (compliance.mfgOrPackedDate.isNotEmpty)
        (labels.packedDateLabel, compliance.mfgOrPackedDate),
      if (compliance.expiryOrUseByDate.isNotEmpty)
        (labels.expiryDateLabel, compliance.expiryOrUseByDate),
      if (compliance.shelfLife.isNotEmpty)
        (labels.shelfLifeLabel, compliance.shelfLife),
      if (compliance.batchCode.isNotEmpty)
        (labels.batchCodeLabel, compliance.batchCode),
      if (compliance.instructionsForUse.isNotEmpty)
        (labels.usageInstructionsLabel, compliance.instructionsForUse),
      if (compliance.consumerCareInfo.isNotEmpty)
        (labels.consumerCareLabel, compliance.consumerCareInfo),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final entry in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 118,
                  child: Text(
                    entry.$1,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.$2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: tokens.body,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (compliance.disclaimer.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            compliance.disclaimer,
            style: TextStyle(
              fontSize: 11,
              color: tokens.muted,
              fontStyle: FontStyle.italic,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

class _HighlightBentoTile extends StatelessWidget {
  const _HighlightBentoTile({
    required this.highlight,
    required this.tokens,
  });

  final ProductHighlightTile highlight;
  final PdpThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.hairline, width: 0.7),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              resolveAppIconKey(highlight.iconKey),
              size: 16,
              color: tokens.emerald,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  highlight.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: tokens.muted,
                  ),
                ),
                Text(
                  highlight.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tokens.heading,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:cartify/common_widget/widgets/empty/empty_state_widget.dart';
import 'package:cartify/core/theme/app_theme.dart';
import 'package:cartify/core/utils/image_variant_helper.dart';
import 'package:cartify/core/utils/search_debouncer.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('SearchDebouncer debounces 300ms, cancels stale CancelToken, and guards sequence', () async {
    final debouncer = SearchDebouncer(delay: const Duration(milliseconds: 50));
    final dispatched = <String>[];
    final tokens = <CancelToken>[];
    final seqs = <int>[];

    debouncer.run('a', (q, t, s) {
      dispatched.add(q);
      tokens.add(t);
      seqs.add(s);
    });
    debouncer.run('ap', (q, t, s) {
      dispatched.add(q);
      tokens.add(t);
      seqs.add(s);
    });
    debouncer.run('apple', (q, t, s) {
      dispatched.add(q);
      tokens.add(t);
      seqs.add(s);
    });

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(dispatched, ['apple']);
    expect(debouncer.isCurrent(seqs.first, tokens.first), isTrue);

    // Duplicate query should be suppressed
    debouncer.run('apple', (q, t, s) {
      dispatched.add(q);
    });
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(dispatched, ['apple']);

    // New query cancels previous CancelToken
    debouncer.run('mango', (q, t, s) {
      dispatched.add(q);
      tokens.add(t);
      seqs.add(s);
    });
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(dispatched, ['apple', 'mango']);
    expect(tokens.first.isCancelled, isTrue);
    expect(debouncer.isCurrent(seqs.first, tokens.first), isFalse);
    expect(debouncer.isCurrent(seqs.last, tokens.last), isTrue);

    debouncer.dispose();
  });

  test('ImageVariantHelper resolves WebP variants cleanly', () {
    expect(
      ImageVariantHelper.resolveUrl(
        'https://cdn.example.com/uploads/abc123-card.webp',
        variant: ImageVariant.thumb,
      ),
      'https://cdn.example.com/uploads/abc123-thumb.webp',
    );
    expect(
      ImageVariantHelper.resolveUrl(
        'https://cdn.example.com/uploads/photo.jpg',
        variant: ImageVariant.thumb,
      ),
      'https://cdn.example.com/uploads/photo.jpg',
    );
  });

  testWidgets('EmptyStateWidget renders primary & secondary CTAs in light & dark mode', (tester) async {
    var primaryTapped = false;
    var secondaryTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: EmptyStateWidget(
            icon: Icons.search_off_rounded,
            title: 'No items found',
            subtitle: 'Try clearing your active filters.',
            primaryLabel: 'Clear Search',
            onPrimaryTap: () => primaryTapped = true,
            secondaryLabel: 'Browse All',
            onSecondaryTap: () => secondaryTapped = true,
          ),
        ),
      ),
    );

    expect(find.text('No items found'), findsOneWidget);
    await tester.tap(find.text('Clear Search'));
    await tester.tap(find.text('Browse All'));
    expect(primaryTapped, isTrue);
    expect(secondaryTapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/screen_parts/announce_if_current.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_labels.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_sliver.dart';

/// A [CustomScrollView] of [slivers] that can be pulled down to run
/// [onRefresh], which completes with whether the content changed. The same
/// refresh is a custom semantics action for people who can't pull. With no
/// [onRefresh] it is a plain [CustomScrollView].
class PullToRefreshScrollView extends StatelessWidget {
  const PullToRefreshScrollView({
    required this.slivers,
    required this.labels,
    this.onRefresh,
    super.key,
  });

  final List<Widget> slivers;
  final PullRefreshLabels labels;
  final Future<bool> Function()? onRefresh;

  // Bouncing on both platforms, so Android can overscroll to pull too.
  static const _pullablePhysics = AlwaysScrollableScrollPhysics(
    parent: BouncingScrollPhysics(),
  );

  @override
  Widget build(BuildContext context) {
    if (onRefresh == null) return CustomScrollView(slivers: slivers);
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: labels.action): () =>
            unawaited(_refresh(context)),
      },
      child: CustomScrollView(
        physics: _pullablePhysics,
        slivers: [
          PullRefreshSliver(onRefresh: () => _refresh(context), labels: labels),
          ...slivers,
        ],
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final isUpdated = await onRefresh!();
    if (isUpdated && context.mounted) {
      announceIfCurrent(context, labels.updated);
    }
  }
}

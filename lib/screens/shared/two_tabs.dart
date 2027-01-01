import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';

/// Two tabs above a list, such as open and closed records.
class TwoTabs extends StatelessWidget {
  const TwoTabs({super.key, required this.labels, required this.onChanged});

  final (String, String) labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: TabBar(
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      dividerHeight: 0,
      labelPadding: const EdgeInsets.only(right: AppSpacing.lg),
      indicatorPadding: const EdgeInsets.only(right: AppSpacing.lg),
      indicatorSize: TabBarIndicatorSize.tab,
      onTap: onChanged,
      tabs: [
        Tab(text: labels.$1),
        Tab(text: labels.$2),
      ],
    ),
  );
}

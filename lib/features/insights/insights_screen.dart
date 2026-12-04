import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.page, Space.sm),
            child: Text('Insights', style: context.text.headlineMedium),
          ),
          const Expanded(
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'Insights are on the way',
              message: 'Spend by tag, by merchant, over time and on a map.',
            ),
          ),
        ],
      ),
    ),
  );
}

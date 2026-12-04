import 'package:material_ui/material_ui.dart';

import '../../core/widgets/common.dart';

class SplitScreen extends StatelessWidget {
  const SplitScreen({super.key, this.paymentId});
  final int? paymentId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Split a bill')),
    body: const EmptyState(
      icon: Icons.call_split_rounded,
      title: 'Bill split is on the way',
      message: 'Snap the bill, say who had what, and share each person\'s amount.',
    ),
  );
}

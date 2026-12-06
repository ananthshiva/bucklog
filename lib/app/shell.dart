import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/tokens.dart';
import '../features/pay/payment_screen.dart';

/// The tab scaffold: Home, History, Pay with UPI (centre), Insights, Settings.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: shell,
      extendBody: false,
      bottomNavigationBar: BucklogNavBar(
        index: shell.currentIndex,
        onSelect: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        onPay: () {
          HapticFeedback.selectionClick();
          openPayWithUpi(context, ref);
        },
      ),
    );
  }
}

class _Dest {
  const _Dest(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon, selectedIcon;
}

const _dests = [
  _Dest('Home', Icons.home_outlined, Icons.home_rounded),
  _Dest('History', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
  _Dest('Insights', Icons.insights_outlined, Icons.insights_rounded),
  _Dest('Settings', Icons.tune_outlined, Icons.tune_rounded),
];

class BucklogNavBar extends StatelessWidget {
  const BucklogNavBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onPay,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget dest(int i) {
      final d = _dests[i];
      final selected = i == index;
      final color = selected ? context.scheme.primary : c.inkMuted;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          label: d.label,
          excludeSemantics: true,
          child: InkResponse(
            onTap: () => onSelect(i),
            radius: 36,
            child: SizedBox(
              height: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: Motion.fast,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                    decoration: BoxDecoration(
                      color: selected
                          ? context.scheme.primaryContainer
                          : Colors.transparent,
                      borderRadius: Radii.pill,
                    ),
                    child: Icon(
                      selected ? d.selectedIcon : d.icon,
                      color: selected ? context.scheme.onPrimaryContainer : color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    d.label,
                    style: context.text.labelSmall?.copyWith(
                      color: color,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              dest(0),
              dest(1),
              Expanded(child: Center(child: PayButton(onPressed: onPay))),
              dest(2),
              dest(3),
            ],
          ),
        ),
      ),
    );
  }
}

/// The big round Pay with UPI button in the middle of the nav bar.
class PayButton extends StatelessWidget {
  const PayButton({super.key, required this.onPressed, this.size = 58});
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = context.scheme;
    return Semantics(
      button: true,
      label: 'Pay with UPI',
      excludeSemantics: true,
      child: Material(
        color: s.primary,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: s.primary.withValues(alpha: 0.5),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(Icons.currency_rupee_rounded, color: s.onPrimary, size: 28),
          ),
        ),
      ),
    );
  }
}

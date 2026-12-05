import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Wordmark: "Trip" in ink, "Bro" in coral.
class Wordmark extends StatelessWidget {
  final double size;
  final Color tripColor;
  const Wordmark({super.key, this.size = 32, this.tripColor = Brand.ink});

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          TextSpan(text: 'Trip', style: TextStyle(color: tripColor)),
          const TextSpan(text: 'Bro', style: TextStyle(color: Brand.coral)),
        ]),
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, letterSpacing: -0.5),
      );
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Brand.border),
          boxShadow: Brand.softShadow,
        ),
        padding: padding,
        child: child,
      );
}

class SelectableCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  const SelectableCard({super.key, required this.selected, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? Brand.coral : Brand.border, width: selected ? 2 : 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: child),
              const SizedBox(width: 8),
              Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? Brand.coral : Brand.mutedLight),
            ],
          ),
        ),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, {super.key, this.color = Brand.teal});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

class WarnBox extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;
  const WarnBox(this.text, {super.key, this.icon = Icons.warning_amber_rounded, this.color = Brand.coral});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Brand.ink, height: 1.35))),
        ]),
      );
}

String rupees(int n) {
  final s = n.toString();
  if (s.length <= 3) return '₹$s';
  // Indian digit grouping: 12,34,567
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

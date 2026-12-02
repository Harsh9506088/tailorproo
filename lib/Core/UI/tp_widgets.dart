import 'package:flutter/material.dart';

import '../../Screens/Order/order_status.dart';
import '../Theme/tokens.dart';

/// An order's token: its short number in a brass ring, the number a tailor
/// says aloud and writes on the cloth tag.
class OrderToken extends StatelessWidget {
  const OrderToken(this.number, {super.key, this.size = 44, this.onDark = false});

  final int number;
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final digits = '$number';
    return Semantics(
      label: 'टोकन $digits',
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onDark ? Colors.transparent : TpColors.brassTint,
          border: Border.all(color: onDark ? TpColors.brassBright : TpColors.brass.withValues(alpha: 0.35), width: 1.2),
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              digits,
              style: TpText.figure(
                size: digits.length > 3 ? 14 : 17,
                weight: FontWeight.w700,
                color: onDark ? TpColors.brassBright : TpColors.brass,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An order's status as a small mark and a word, in the status colour.
/// The mark's shape changes too (hollow, half, full, check), so the state
/// reads without colour.
class StatusLabel extends StatelessWidget {
  const StatusLabel(this.status, {super.key, this.onDark = false, this.late = false});

  final String status;
  final bool onDark;
  final bool late;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? TpColors.onBrand : (late ? TpColors.late : OrderStatusWords.color(status));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusMark(status: status, color: color),
        const SizedBox(width: 6),
        Text(OrderStatusWords.label(context, status), style: TpText.label(color: color)),
      ],
    );
  }
}

class _StatusMark extends StatelessWidget {
  const _StatusMark({required this.status, required this.color});

  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = status.toUpperCase();
    if (s == 'DELIVERED') return Icon(Icons.check_rounded, size: 16, color: color);
    if (s == 'CANCELLED' || s == 'RETURNED') return Icon(Icons.close_rounded, size: 16, color: color);
    final fill = switch (s) {
      'READY' => 1.0,
      'IN_PROGRESS' => 0.5,
      _ => 0.0,
    };
    return SizedBox(
      width: 12,
      height: 12,
      child: CustomPaint(painter: _MarkPainter(color, fill)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, this.fill);
  final Color color;
  final double fill;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(c, r - 0.8, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.6);
    if (fill >= 1) {
      canvas.drawCircle(c, r - 0.8, Paint()..color = color);
    } else if (fill > 0) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r - 0.8), -1.5708, 3.1416, true, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color || old.fill != fill;
}

/// A section's name above its content, with an optional action at the right.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing, this.padding});

  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(TpSpace.gutter, TpSpace.l, TpSpace.gutter, TpSpace.xs),
      child: Row(
        children: [
          Expanded(child: Text(text, style: TpText.heading())),
          ?trailing,
        ],
      ),
    );
  }
}

/// What a screen shows when a list has nothing in it: a drawn mark, one line
/// saying so, and the action that fills it, if there is one.
class EmptyNote extends StatelessWidget {
  const EmptyNote({super.key, required this.icon, required this.title, this.action});

  final IconData icon;
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: TpSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: TpColors.inkFaint),
          const SizedBox(height: TpSpace.s),
          Text(title, textAlign: TextAlign.center, style: TpText.body(color: TpColors.inkMuted)),
          if (action != null) ...[const SizedBox(height: TpSpace.m), action!],
        ],
      ),
    );
  }
}

/// A failure, said plainly, with a way to try again.
class ErrorNote extends StatelessWidget {
  const ErrorNote({super.key, required this.message, required this.retryLabel, required this.onRetry});

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: TpSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 32, color: TpColors.inkFaint),
          const SizedBox(height: TpSpace.s),
          Text(message, textAlign: TextAlign.center, style: TpText.body(color: TpColors.inkMuted)),
          const SizedBox(height: TpSpace.s),
          OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}

/// Grey rows shaped like the real list while it loads.
class RowsSkeleton extends StatelessWidget {
  const RowsSkeleton({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w) => Container(
          width: w,
          height: 14,
          decoration: BoxDecoration(color: TpColors.sunk, borderRadius: BorderRadius.circular(6)),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < rows; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: TpSpace.m),
            child: Row(
              children: [
                Container(width: 44, height: 44, decoration: const BoxDecoration(color: TpColors.sunk, shape: BoxShape.circle)),
                const SizedBox(width: TpSpace.s),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [bar(140), const SizedBox(height: TpSpace.xs), bar(210)],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A labelled fact as one row: the label at the left, the value at the
/// right, for an order's dates, number and the like.
class FactRow extends StatelessWidget {
  const FactRow({super.key, required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: TpSpace.gutter, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TpText.body(color: TpColors.inkMuted)),
          const SizedBox(width: TpSpace.m),
          Expanded(
            child: Text(value, textAlign: TextAlign.end, style: TpText.bodyStrong(color: valueColor ?? TpColors.ink)),
          ),
        ],
      ),
    );
  }
}

/// Rows grouped on one white sheet with hairlines between them: the one
/// place a container earns its keep, holding facts that belong together.
class GroupedRows extends StatelessWidget {
  const GroupedRows({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: TpSpace.m),
      decoration: BoxDecoration(
        color: TpColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(color: TpColors.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: TpSpace.gutter),
            children[i],
          ],
        ],
      ),
    );
  }
}

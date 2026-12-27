import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import '../../core/discovery_api.dart';
import '../../core/words.dart';

/// What the market has sold so far. It is dark in both themes.
/// A dash stands for totals that have not arrived: never a number.
class SalesCard extends StatelessWidget {
  const SalesCard(this.sales, {super.key});
  final MarketSales? sales;

  static const _gold = Color(0xFFD2AA4E);
  static const _line = Color(0xFFC4A453);
  static const _rule = Color(0xFF5A523B);

  /// The gold light across the dark card.
  static Decoration _dress(BuildContext context) => SeenStyle.box(
    context,
    SeenSurface.ink,
    corners: SeenCurve.card,
    frame: const BorderSide(color: _line),
    classic: BoxDecoration(
      borderRadius: SeenRadius.card,
      border: Border.all(color: _line),
      gradient: const LinearGradient(
        colors: [
          Color(0xFF171717),
          Color(0xFF27231A),
          Color(0xFF37301E),
          Color(0xFF2A261A),
          Color(0xFF171715),
        ],
        stops: [.16, .33, .5, .65, .82],
      ),
    ),
  );

  static List<Widget> _totals(
    BuildContext context,
    MarketSales? sold, {
    double disc = 40,
  }) {
    final say = context.say;
    return [
      _Total(
        icon: const _BagPainter(),
        label: say('المنتجات المباعة', 'Products sold'),
        value: sold == null ? null : _grouped(sold.products),
        unit: say('منتج', 'items'),
        color: Seen.paper,
        disc: disc,
      ),
      _Total(
        icon: const _WalletPainter(),
        label: say('إجمالي المبيعات', 'Total sales'),
        value: sold?.total,
        unit: say('ر.ي', 'YER'),
        color: _gold,
        disc: disc,
      ),
    ];
  }

  static String _grouped(int n) =>
      '$n'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    final [products, total] = _totals(context, sales);
    return Container(
      constraints: const BoxConstraints(minHeight: 77),
      decoration: _dress(context),
      child: Row(
        children: [
          Expanded(child: products),
          Container(width: 1, height: 44, color: _rule),
          Expanded(child: total),
        ],
      ),
    );
  }
}

/// The same card for one store, upright beside its name.
class StoreSalesCard extends StatelessWidget {
  const StoreSalesCard(this.sales, {super.key});
  final MarketSales? sales;

  @override
  Widget build(BuildContext context) {
    final [products, total] = SalesCard._totals(context, sales, disc: 32);
    return Container(
      constraints: const BoxConstraints(minHeight: 150),
      decoration: SalesCard._dress(context),
      child: Column(
        children: [
          Expanded(child: products),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: SalesCard._rule,
          ),
          Expanded(child: total),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.disc,
  });
  static const _ring = Color(0x3DE0CE9A);
  final CustomPainter icon;
  final String label, unit;
  final String? value;
  final Color color;
  final double disc;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final amount = value;
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: disc < 40 ? 11 : 15, end: 8),
        child: Row(
          children: [
            Container(
              width: disc,
              height: disc,
              decoration: SeenStyle.box(
                context,
                SeenSurface.ink,
                corners: null,
                frame: const BorderSide(color: _ring),
                classic: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Seen.paper.withValues(alpha: .035),
                  border: Border.all(color: _ring),
                ),
              ),
              child: CustomPaint(painter: icon),
            ),
            const SizedBox(width: SeenSpace.s),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fit(
                    Text(
                      label,
                      maxLines: 1,
                      style: t.bodyMedium!.copyWith(
                        fontSize: 10.5,
                        color: const Color(0xFFDCDCDC),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  _fit(
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: amount == null ? '—' : ltr(amount)),
                          if (amount != null)
                            TextSpan(
                              text: '\u00a0$unit',
                              style: t.bodyMedium!.copyWith(
                                fontSize: SeenType.tiny,
                                color: SalesCard._gold,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      style: t.headlineSmall!.copyWith(
                        fontSize: 15.5,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A long total gets smaller. It is never cut.
  Widget _fit(Widget child) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );
}

/// Line drawings on a 40-point disc, measured from its centre.
abstract class _LinePainter extends CustomPainter {
  const _LinePainter();
  Path get path;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 39);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFDDB65A),
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) => false;
}

class _BagPainter extends _LinePainter {
  const _BagPainter();
  @override
  Path get path => Path()
    // Body, wider at its base.
    ..moveTo(-5.2, -4.1)
    ..lineTo(5.2, -4.1)
    ..quadraticBezierTo(7.1, -4.1, 7.3, -2.2)
    ..lineTo(7.9, 5.6)
    ..quadraticBezierTo(8.1, 8.9, 5, 8.9)
    ..lineTo(-5, 8.9)
    ..quadraticBezierTo(-8.1, 8.9, -7.9, 5.6)
    ..lineTo(-7.3, -2.2)
    ..quadraticBezierTo(-7.1, -4.1, -5.2, -4.1)
    ..close()
    // Handle.
    ..moveTo(-3.25, -1.3)
    ..lineTo(-3.25, -5.4)
    ..arcToPoint(const Offset(3.25, -5.4), radius: const Radius.circular(3.25))
    ..lineTo(3.25, -1.3);
}

class _WalletPainter extends _LinePainter {
  const _WalletPainter();
  @override
  Path get path {
    final p = Path()
      // Left edge and flap.
      ..moveTo(-7.7, -2.8)
      ..lineTo(-7.7, -3.7)
      ..quadraticBezierTo(-7.7, -5.2, -6.2, -5.7)
      ..lineTo(3, -8.9)
      ..quadraticBezierTo(5.7, -9.6, 5.7, -5.4)
      // Top and right edge, down to the clasp.
      ..moveTo(-6.9, -5.3)
      ..lineTo(6.8, -5.3)
      ..quadraticBezierTo(8.7, -5.3, 8.7, -3.4)
      ..lineTo(8.7, -1.3)
      // Clasp.
      ..moveTo(9.5, -1.3)
      ..lineTo(5.4, -1.3)
      ..arcToPoint(
        const Offset(5.4, 2.8),
        radius: const Radius.circular(2.05),
        clockwise: false,
      )
      ..lineTo(9.5, 2.8)
      ..close()
      // Below the clasp to the coins.
      ..moveTo(8.7, 2.8)
      ..lineTo(8.7, 4.8)
      ..quadraticBezierTo(8.7, 6.7, 6.8, 6.7)
      ..lineTo(1.3, 6.7);
    // Coins.
    const left = -9.2, right = -1.0, bend = Radius.elliptical(4.1, 1.95);
    p.addOval(const Rect.fromLTRB(left, -.75, right, 3.15));
    for (final y in const [3.1, 5.1, 7.0]) {
      p
        ..moveTo(left, y)
        ..arcToPoint(Offset(right, y), radius: bend, clockwise: false);
    }
    return p
      ..moveTo(left, 1.2)
      ..lineTo(left, 7)
      ..moveTo(right, 1.2)
      ..lineTo(right, 7);
  }
}

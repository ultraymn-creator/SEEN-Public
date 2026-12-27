import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/data/sale_models.dart';

/// Products and charges of one branch shipment, before and after ordering.
class ShipmentBill extends StatelessWidget {
  const ShipmentBill(this.g, {super.key});
  final Bill g;
  @override
  Widget build(BuildContext context) {
    final s = context.say, money = context.cash;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in g.lines) ...[
          Text(line.title, style: t.bodyLarge),
          if (line.exchange case final label?)
            Text(label, textDirection: TextDirection.ltr, style: t.bodySmall),
          SeenAmount(
            '${line.quantity} ${line.unit} × ${money(line.price)}',
            money(line.total),
          ),
          if (line.net case final net? when net != line.total)
            SeenAmount(s('بعد الخصم', 'After discount'), money(net)),
        ],
        const Divider(),
        SeenAmount(s('المنتجات', 'Products'), money(g.subtotal)),
        if (g.discount > 0)
          SeenAmount(s('الخصم', 'Discount'), money(-g.discount)),
        if (g.baseFee case final base? when base != g.fee) ...[
          SeenAmount(s('أجرة التوصيل', 'Delivery fee'), money(base)),
          SeenAmount(s('إعفاء من سين', 'SEEN waiver'), money(g.fee - base)),
        ],
        SeenAmount(
          s('التوصيل عليك', 'Delivery you pay'),
          g.fee == 0 ? s('مجاني', 'Free') : money(g.fee),
        ),
        SeenAmount(
          s('إجمالي الشحنة', 'Shipment total'),
          money(g.total),
          strong: true,
        ),
      ],
    );
  }
}

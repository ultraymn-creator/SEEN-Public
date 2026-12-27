part of '../../main.dart';

class OrderBadge extends StatelessWidget {
  const OrderBadge(this.state, {super.key});
  final String state;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: SeenStyle.box(
      context,
      state == 'failed' ? SeenSurface.danger : SeenSurface.chosen,
      corners: SeenCurve.tag,
      classic: BoxDecoration(
        color: state == 'failed'
            ? Theme.of(context).colorScheme.errorContainer
            : Seen.gold.withValues(alpha: .23),
        borderRadius: SeenRadius.small,
      ),
    ),
    child: Text(
      state == 'confirmed'
          ? context.say('جديد', 'New')
          : orderState(context, state),
      style: Theme.of(context).textTheme.labelMedium,
    ),
  );
}

class OrderLine extends StatelessWidget {
  const OrderLine(this.line, {super.key, this.details = false});
  final RowData line;
  final bool details;
  @override
  Widget build(BuildContext context) {
    final l = line, t = Theme.of(context), s = context.say;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 54,
                child: FittedBox(child: ProductThumb(l['image'])),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l['title'],
                      maxLines: details ? null : 2,
                      overflow: details ? null : TextOverflow.ellipsis,
                      style: t.textTheme.titleSmall,
                    ),
                    Text(
                      "${l['qty']} ${l['unit']}",
                      style: t.textTheme.bodyMedium,
                    ),
                    if (details && l['exchange'] != null) ...[
                      Text(l['exchange'], textDirection: TextDirection.ltr),
                      Text(
                        "${s('العمولة', 'Commission')} · ${l['original_commission']}",
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  orderAmount(context, l['total']),
                  style: t.textTheme.labelLarge,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          if (details) ...[
            const SizedBox(height: 6),
            Text(l['sku'], style: t.textTheme.bodySmall),
            if (l['warehouse'] != null)
              Text(
                "${s('المستودع', 'Warehouse')} · ${l['warehouse']}   •   ${l['qty'] * l['factor']} ${l['base_unit']}",
                style: t.textTheme.bodyMedium,
              ),
          ],
        ],
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard(this.order, this.open, {super.key});
  final RowData order;
  final VoidCallback? open;
  @override
  Widget build(BuildContext context) {
    final g = order,
        t = Theme.of(context),
        s = context.say,
        lines = g['lines'] as List;
    final urgent =
        g['eligible'] == true &&
        ['confirmed', 'preparing', 'failed', 'accepted'].contains(g['state']);
    final label = switch (g['state']) {
      'confirmed' => s('مراجعة وقبول', 'Review order'),
      'preparing' => s('متابعة التجهيز', 'Continue packing'),
      'accepted' => s('تسليم للمندوب', 'Courier handoff'),
      'failed' => s('مراجعة العودة', 'Review return'),
      _ => s('تفاصيل الطلب', 'Order details'),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SeenPress(
        child: SeenPlate(
          kind: SeenSurface.card,
          corners: SeenCurve.card,
          shape: RoundedRectangleBorder(
            borderRadius: SeenRadius.card,
            side: BorderSide(color: t.colorScheme.outlineVariant),
          ),
          color: t.colorScheme.surface,
          child: InkWell(
            borderRadius: SeenRadius.card,
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              orderTitle(context, g),
                              style: t.textTheme.titleMedium,
                            ),
                            Text(
                              "${g['branch']} · ${shipmentText(context, g)}",
                              style: t.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: OrderBadge(g['state']),
                        ),
                      ),
                    ],
                  ),
                  Text(g['created_at'], style: t.textTheme.bodySmall),
                  const Divider(height: SeenSpace.l),
                  if (lines.isNotEmpty)
                    OrderLine(lines.first)
                  else
                    Text(s('لا توجد أصناف', 'No items')),
                  if (lines.length > 1)
                    Text(
                      "${s('أصناف أخرى', 'More items')} +${lines.length - 1}",
                    ),
                  const Divider(height: SeenSpace.l),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 10,
                    children: [
                      Text(s('قيمة المنتجات', 'Goods total')),
                      Text(
                        orderAmount(context, g['subtotal'] - g['discount']),
                        style: t.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 14,
                    ),
                    decoration: SeenStyle.box(
                      context,
                      urgent ? SeenSurface.primary : SeenSurface.control,
                      corners: SeenCurve.control,
                      classic: BoxDecoration(
                        color: urgent
                            ? Seen.gold
                            : t.colorScheme.surfaceContainerLow,
                        borderRadius: SeenRadius.card,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          size: 20,
                          color: urgent ? Seen.ink : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            label,
                            style: t.textTheme.labelLarge?.copyWith(
                              color: urgent ? Seen.ink : null,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: urgent ? Seen.ink : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

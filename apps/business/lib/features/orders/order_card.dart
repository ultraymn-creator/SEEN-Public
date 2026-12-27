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
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          shipmentText(context, order),
                          style: t.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: OrderBadge(order['state']),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${orderTitle(context, order)} · ${order['branch']}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              order['created_at'],
                              style: t.textTheme.bodySmall,
                            ),
                            Text(
                              orderAmount(
                                context,
                                order['subtotal'] - order['discount'],
                              ),
                              style: t.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        semanticLabel: context.say(
                          'تفاصيل الشحنة',
                          'Shipment details',
                        ),
                      ),
                    ],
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

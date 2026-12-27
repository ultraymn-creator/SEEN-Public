part of '../../main.dart';

// Signed amounts keep their sign beside the number in both directions.
String financeAmount(BuildContext c, int n) =>
    "\u2066${n < 0 ? '-' : ''}${displayPrice(n.abs())}\u2069 ${c.say('ر.ي', 'YER')}";
String financeRate(int bps) =>
    "\u2066${bps % 100 == 0 ? bps ~/ 100 : bps / 100}%\u2069";

/// Space above each group in the money and account pages.
const panelGap = EdgeInsets.only(top: SeenSpace.m);

class FinanceLine extends StatelessWidget {
  const FinanceLine(this.title, this.value, {super.key, this.strong = false});
  final String title, value;
  final bool strong;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Text(title, style: strong ? t.titleSmall : t.bodyMedium),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: strong ? t.titleMedium : t.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class FinanceEntry extends StatelessWidget {
  const FinanceEntry(this.item, this.open, {super.key, this.showOrder = true});
  final RowData item;
  final VoidCallback? open;
  final bool showOrder;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context), e = item;
    final (icon, title) = switch (e['type']) {
      'sale' => (
        Icons.receipt_long_outlined,
        s('طلب مسلّم', 'Delivered order'),
      ),
      'refund' => (Icons.assignment_return_outlined, s('مرتجع', 'Refund')),
      _ => (Icons.payments_outlined, s('دفعة مسددة لك', 'Paid to you')),
    };
    final amount = e['amount'] as int;
    return SeenRow(
      inside: const EdgeInsets.symmetric(horizontal: 12),
      child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title, style: t.textTheme.titleSmall),
      subtitle: Text(
        [
          if (showOrder)
            "${orderTitle(context, e)} · ${s('الشحنة', 'Shipment')} ${e['shipment_id']}",
          [if (showOrder) e['branch'], ltr(e['created_at'])].join(' · '),
          if (e['reference'] != null)
            "${s('المرجع', 'Reference')} ${ltr(e['reference'])}",
        ].join('\n'),
      ),
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120),
        child: Text(
          financeAmount(
            context,
            e['type'] == 'payment' ? amount.abs() : amount,
          ),
          textAlign: TextAlign.end,
          style: t.textTheme.labelLarge,
        ),
      ),
      onTap: open,
    ),
    );
  }
}

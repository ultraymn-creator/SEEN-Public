part of '../../main.dart';

class FinanceView extends StatelessWidget {
  const FinanceView(
    this.data, {
    super.key,
    required this.items,
    required this.kind,
    required this.onKind,
    required this.onOpen,
  });
  final RowData data;
  final List items;
  final String kind;
  final ValueChanged<String>? onKind;
  final ValueChanged<int>? onOpen;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context), d = data;
    final RowData sum = d['summary'], terms = d['terms'], fee = d['commission'];
    final int net = sum['gross'] - sum['discount'];
    final trend = d['trend'] as List,
        products = d['products'] as List,
        branches = d['branches'] as List;
    final int peak = trend.fold(0, (m, p) => p['net'] > m ? p['net'] : m);
    final incomplete = terms['missing'] > 0 || terms['unrated'] > 0;
    String amount(int n) => financeAmount(context, n);
    final kinds = {
      'all': s('الكل', 'All'),
      'sales': s('المبيعات', 'Sales'),
      'refunds': s('المرتجعات', 'Refunds'),
      'payments': s('الدفعات', 'Payments'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeenInkCard(
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s('مستحق لك الآن', 'Due to you now')),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    amount(d['balance']),
                    style: t.textTheme.headlineMedium?.copyWith(
                      color: Seen.gold,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s(
                    'رصيد لم تسدده الشركة بعد، لكل الفترات.',
                    'Not yet paid by the company, across all periods.',
                  ),
                ),
                if (d['settling'] > 0)
                  Text(
                    "${s('منه قيد التسوية', 'In settlement')}: ${amount(d['settling'])}",
                  ),
                if (d['open_returns'] > 0)
                  Text(
                    s(
                      "مرتجعات لم تُحسم: ${d['open_returns']}. قد تخفّض الرصيد.",
                      "Unresolved returns: ${d['open_returns']}. They may reduce this balance.",
                    ),
                  ),
              ],
            ),
          ),
        ),
        SeenPanel(
          margin: panelGap,
          title: s('ملخص الفترة', 'Period summary'),
          children: [
            FinanceLine(
              s('طلبات مسلّمة', 'Delivered orders'),
              "${sum['orders']}",
            ),
            FinanceLine(
              s('المبيعات قبل الخصم', 'Gross sales'),
              amount(sum['gross']),
            ),
            if (sum['discount'] != 0)
              FinanceLine(s('الخصومات', 'Discounts'), amount(-sum['discount'])),
            FinanceLine(s('صافي المبيعات', 'Net sales'), amount(net)),
            FinanceLine(
              s('عمولة الشركة المخصومة', 'Commission charged'),
              amount(-sum['commission']),
            ),
            if (sum['store_freight'] != 0)
              FinanceLine(
                s('أجور توصيل للمتجر', 'Store delivery fees'),
                amount(sum['store_freight']),
              ),
            if (sum['refund_count'] > 0)
              FinanceLine(
                s(
                  "أثر المرتجعات (${sum['refund_count']})",
                  "Refund effect (${sum['refund_count']})",
                ),
                amount(sum['refunds']),
              ),
            const Divider(),
            FinanceLine(
              s('إيرادك من الفترة', 'Your earnings'),
              amount(sum['earned']),
              strong: true,
            ),
            FinanceLine(
              s('سُدد لك خلال الفترة', 'Paid to you in this period'),
              amount(sum['paid']),
            ),
            const SizedBox(height: 6),
            Text(
              s(
                'يُحسب بتاريخ التسليم أو الرد أو السداد. الإيراد ليس صافي ربح، فهو لا يشمل تكلفة بضاعتك ومصاريفك.',
                'Based on delivery, refund or payment dates. Earnings are not net profit: your own costs are not included.',
              ),
              style: t.textTheme.bodySmall,
            ),
          ],
        ),
        SeenPanel(
          margin: panelGap,
          title: s('العمولة والإعفاء', 'Commission and waivers'),
          children: [
            if (fee['bps'] == null)
              Text(
                s(
                  'لم تعتمد الشركة نسبة عمولة سارية بعد.',
                  'The company has not approved a current rate.',
                ),
              )
            else
              FinanceLine(
                fee['scope'] == 'shop'
                    ? s('النسبة الخاصة بمتجرك', 'Your store’s rate')
                    : s('النسبة العامة الحالية', 'Current general rate'),
                financeRate(fee['bps']),
              ),
            if (fee['categories'] == true)
              Text(
                s(
                  'لبعض الأقسام نسب خاصة تظهر في تفاصيل الطلب.',
                  'Some categories have their own rate, shown in order details.',
                ),
                style: t.textTheme.bodySmall,
              ),
            if (fee['free_until'] != null)
              Text(
                s(
                  "إعفاء سارٍ حتى ${ltr(fee['free_until'])} بتوقيت مأرب",
                  "Waiver active until ${ltr(fee['free_until'])} Marib time",
                ),
              ),
            if (fee['next_from'] != null)
              Text(
                s(
                  "إعفاء قادم من ${ltr(fee['next_from'])} إلى ${ltr(fee['next_until'])} بتوقيت مأرب",
                  "Next waiver ${ltr(fee['next_from'])} to ${ltr(fee['next_until'])} Marib time",
                ),
              ),
            if (sum['orders'] > 0) ...[
              const Divider(),
              FinanceLine(
                s('العمولة قبل الإعفاء', 'Commission before waivers'),
                incomplete
                    ? s('غير مكتملة', 'Incomplete')
                    : amount(terms['base']),
              ),
              FinanceLine(
                s('أُعفيت منه', 'Waived'),
                incomplete
                    ? s('غير مكتمل', 'Incomplete')
                    : amount(terms['waived']),
              ),
              if (terms['unrated'] > 0)
                Text(
                  s(
                    "طلبات أُكدت دون نسبة معتمدة: ${terms['unrated']}. لم تُخصم منها عمولة عند التسليم.",
                    "Orders confirmed without an approved rate: ${terms['unrated']}. No commission was charged on delivery.",
                  ),
                  style: t.textTheme.bodySmall,
                ),
              if (terms['missing'] > 0)
                Text(
                  s(
                    "طلبات لا تتوفر شروطها المحفوظة: ${terms['missing']}.",
                    "Orders without saved terms: ${terms['missing']}.",
                  ),
                  style: t.textTheme.bodySmall,
                ),
            ],
          ],
        ),
        if (trend.length > 1)
          SeenPanel(
            margin: panelGap,
            title: d['monthly'] == true
                ? s('صافي المبيعات شهريًا', 'Net sales by month')
                : s('صافي المبيعات يوميًا', 'Net sales by day'),
            children: [
              for (final p in trend)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FinanceLine(ltr(p['slot']), amount(p['net'])),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FractionallySizedBox(
                          widthFactor: peak == 0
                              ? 0
                              : (p['net'] / peak).clamp(0.0, 1.0).toDouble(),
                          child: Container(
                            height: 8,
                            decoration: SeenStyle.box(
                              context,
                              SeenSurface.primary,
                              corners: null,
                              classic: BoxDecoration(
                                color: Seen.gold,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        if (products.isNotEmpty)
          SeenPanel(
            margin: panelGap,
            title: s('الأعلى مبيعًا', 'Top products'),
            children: [
              for (final p in products)
                FinanceLine(
                  "${p['title']}\n${p['qty']} ${p['unit']}",
                  amount(p['total']),
                ),
              Text(
                s(
                  'قبل خصم الطلب والمرتجعات.',
                  'Before order discounts and refunds.',
                ),
                style: t.textTheme.bodySmall,
              ),
            ],
          ),
        if (branches.length > 1)
          SeenPanel(
            margin: panelGap,
            title: s('أداء الفروع', 'Branch performance'),
            children: [
              for (final b in branches)
                FinanceLine(
                  "${b['name']}\n${s('طلبات', 'Orders')} ${b['orders']}",
                  amount(b['net']),
                ),
              Text(
                s('صافي المبيعات قبل المرتجعات.', 'Net sales before refunds.'),
                style: t.textTheme.bodySmall,
              ),
            ],
          ),
        const SizedBox(height: SeenSpace.l),
        Text(s('الحركات', 'Transactions'), style: t.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final k in kinds.entries)
              ChoiceChip(
                showCheckmark: false,
                shape: SeenStyle.glass(context) ? null : const StadiumBorder(),
                selectedColor: SeenStyle.glass(context)
                    ? null
                    : t.colorScheme.onSurface,
                selected: k.key == kind,
                label: Text(
                  k.value,
                  style: t.textTheme.labelMedium?.copyWith(
                    color: k.key == kind
                        ? t.colorScheme.surface
                        : t.colorScheme.onSurface,
                  ),
                ),
                onSelected: onKind == null ? null : (_) => onKind!(k.key),
              ),
          ],
        ),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              s(
                'لا توجد حركات في هذه الفترة.',
                'No transactions in this period.',
              ),
            ),
          ),
        for (final e in items)
          FinanceEntry(
            e,
            onOpen == null ? null : () => onOpen!(e['shipment_id']),
            key: ValueKey(e['id']),
          ),
      ],
    );
  }
}

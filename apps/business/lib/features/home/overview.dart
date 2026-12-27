part of '../../main.dart';

class BranchOverview extends StatelessWidget {
  final ScrollController? scroll;
  const BranchOverview({
    this.scroll,
    super.key,
    required this.data,
    required this.period,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onPeriod,
    required this.onOrders,
    this.onRecent,
    this.onUrgent,
    required this.onProducts,
    required this.onNew,
    required this.onStock,
    required this.onInbox,
    required this.onManage,
    this.onSales,
  });
  final RowData? data;
  final bool loading;
  final Object? error;
  final String period;
  final ValueChanged<String> onPeriod;
  final Future<void> Function() onRefresh;
  final ValueChanged<int>? onRecent;
  final VoidCallback? onUrgent, onSales;
  final VoidCallback onOrders, onProducts, onNew, onStock, onInbox, onManage;
  @override
  Widget build(BuildContext context) {
    final s = context.say, theme = Theme.of(context), d = data;
    if (d == null)
      return Center(
        child: error == null
            ? const SeenLoading()
            : FailedRead(error!, onRefresh),
      );
    String money(int amount) {
      final n = (amount ~/ 100).toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
      return amount % 100 == 0
          ? n
          : '$n.${(amount % 100).toString().padLeft(2, '0')}';
    }

    final currency = s('ر.ي', 'YER');
    final periods = {
      'all': s('كل الوقت', 'All time'),
      'today': s('اليوم', 'Today'),
      'week': s('آخر ٧ أيام', 'Last 7 days'),
      'month': s('آخر ٣٠ يومًا', 'Last 30 days'),
    };
    Widget task(
      IconData icon,
      String title,
      String subtitle,
      VoidCallback? action, {
      bool urgent = false,
    }) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: SeenStyle.box(
        context,
        urgent ? SeenSurface.chosen : SeenSurface.card,
        corners: SeenCurve.menu,
        classic: BoxDecoration(
          borderRadius: SeenRadius.card,
          border: Border.all(
            color: urgent ? Seen.gold : theme.colorScheme.outlineVariant,
          ),
          color: urgent ? Seen.gold.withValues(alpha: .09) : null,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 3,
          ),
          leading: SeenSymbol(icon),
          title: Text(title, style: theme.textTheme.labelLarge),
          subtitle: Text(subtitle),
          trailing: action == null ? null : const Icon(Icons.chevron_right),
          onTap: action,
        ),
      ),
    );
    Widget metric(String title, int value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
          Text(
            '$value',
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
    final ready = d['confirmed'] + d['preparing'];
    return SeenBody(
      child: SeenRefresh(
        onRefresh: onRefresh,
        child: ListView(
          key: const PageStorageKey('overview'),
          controller: scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            SeenSpace.l,
            2,
            SeenSpace.l,
            26 + SeenStyle.under(context),
          ),
          children: [
            if (d['active'] != true)
              task(
                Icons.pause_circle_outline,
                s('الفرع متوقف', 'Branch paused'),
                s('راجع حالة الفرع', 'Review branch settings'),
                onManage,
                urgent: true,
              ),
            if (ready > 0 || d['failed'] > 0)
              task(
                Icons.assignment_outlined,
                s('طلبات تحتاج متابعتك', 'Orders need attention'),
                s(
                  "جديدة ${d['confirmed']} · قيد التجهيز ${d['preparing']} · تعذر تسليمها ${d['failed']}",
                  "New ${d['confirmed']} · Preparing ${d['preparing']} · Failed ${d['failed']}",
                ),
                onUrgent ?? onOrders,
                urgent: true,
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s('نظرة عامة', 'Overview'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                PopupMenuButton<String>(
                  initialValue: period,
                  onSelected: onPeriod,
                  itemBuilder: (_) => [
                    for (final entry in periods.entries)
                      if (SeenStyle.glass(context))
                        CheckedPopupMenuItem(
                          value: entry.key,
                          checked: entry.key == period,
                          child: Text(entry.value),
                        )
                      else
                        PopupMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                  ],
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      vertical: SeenStyle.glass(context) ? 4 : 0,
                    ),
                    padding: SeenStyle.glass(context)
                        ? const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 14,
                          )
                        : const EdgeInsets.symmetric(vertical: 14),
                    decoration: SeenStyle.box(
                      context,
                      SeenSurface.control,
                      corners: SeenCurve.control,
                      classic: const BoxDecoration(),
                    ),
                    child: Row(
                      children: [
                        Text(periods[period]!),
                        const Icon(Icons.keyboard_arrow_down, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SeenInkCard(
              padding: EdgeInsets.zero,
              child: CustomPaint(
                painter: _GoldLines(Directionality.of(context)),
                child: Padding(
                  padding: const EdgeInsets.all(SeenSpace.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s('مبيعات الطلبات المسلّمة', 'Delivered sales'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${money(d['sales'])} $currency',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const Divider(color: Colors.white24, height: 30),
                      Row(
                        children: [
                          metric(
                            s('طلبات مكتملة', 'Delivered'),
                            d['completed'],
                          ),
                          Container(
                            height: 34,
                            width: 1,
                            color: Colors.white24,
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          metric(
                            s('قيد التجهيز الآن', 'Preparing now'),
                            d['preparing'],
                          ),
                        ],
                      ),
                      if (onSales != null)
                        TextButton.icon(
                          style: SeenStyle.button(
                            context,
                            SeenSurface.primary,
                            classic: TextButton.styleFrom(
                              foregroundColor: Seen.gold,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                          onPressed: onSales,
                          icon: const Icon(Icons.payments_outlined, size: 20),
                          label: Text(
                            s('التقارير والمستحقات', 'Reports and earnings'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: FilledButton.icon(
                    onPressed: loading ? null : onNew,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(s('إضافة منتج', 'Add product')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 5,
                  child: OutlinedButton.icon(
                    onPressed: loading ? null : onStock,
                    icon: const Icon(Icons.warehouse_outlined, size: 20),
                    label: Text(s('المخزون', 'Stock')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SeenSpace.l),
            Text(
              s('مهام الفرع', 'Branch tasks'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (d['warehouses'] == 0)
              task(
                Icons.warehouse_outlined,
                s('أنشئ أول مستودع', 'Create a warehouse'),
                s('حدّد مكان حفظ مخزون الفرع', 'Set up stock for this branch'),
                onStock,
              )
            else if (d['offers'] == 0)
              task(
                Icons.add_box_outlined,
                s('أضف أول منتج', 'Add your first product'),
                s('المستودع جاهز', 'Warehouse ready'),
                onNew,
              )
            else if (d['published'] == 0)
              task(
                Icons.inventory_2_outlined,
                s('راجع نشر المنتجات', 'Review products'),
                s('لا توجد منتجات منشورة', 'No published offers'),
                onProducts,
              )
            else if (d['short'] > 0)
              task(
                Icons.inventory_outlined,
                s('راجع مخزون الفرع', 'Check inventory'),
                s(
                  "${d['short']} عروض دون الحد الأدنى للطلب",
                  "${d['short']} offers below minimum order",
                ),
                onProducts,
              )
            else if (ready == 0 && d['failed'] == 0)
              task(
                Icons.check_circle_outline,
                s('لا توجد طلبات تنتظر التجهيز', 'No orders waiting'),
                s('ستظهر هنا الطلبات الجديدة.', 'New orders will appear here.'),
                null,
              )
            else
              task(
                Icons.assignment_outlined,
                s('متابعة الطلبات', 'Track orders'),
                s('عرض حالة الطلبات والمرتجعات', 'View orders and returns'),
                onOrders,
              ),
            if (d['unread'] > 0)
              task(
                Seen.chat,
                s('رسائل الفرع', 'Branch inbox'),
                s("${d['unread']} غير مقروءة", "${d['unread']} unread"),
                onInbox,
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s('أحدث الطلبات', 'Recent orders'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: onOrders,
                  child: Text(s('كل الطلبات', 'All orders')),
                ),
              ],
            ),
            if (d['items'].isEmpty)
              Text(
                s(
                  'لم تصل طلبات لهذا الفرع بعد.',
                  'No orders for this branch yet.',
                ),
              ),
            for (final order in d['items'])
              Container(
                margin: const EdgeInsets.only(bottom: 9),
                decoration: SeenStyle.box(
                  context,
                  SeenSurface.card,
                  corners: SeenCurve.menu,
                  classic: BoxDecoration(
                    borderRadius: SeenRadius.card,
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                  borderRadius: SeenRadius.card,
                  onTap: onRecent == null
                      ? onOrders
                      : () => onRecent!(order['id']),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: [
                        if (order['image'] != null) ...[
                          SizedBox.square(
                            dimension: 48,
                            child: FittedBox(
                              child: ProductThumb(order['image']),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s(
                                  "طلب رقم ${order['purchase_id'] ?? order['id']}",
                                  "Order #${order['purchase_id'] ?? order['id']}",
                                ),
                                style: theme.textTheme.labelLarge,
                              ),
                              if (order['first'] != null)
                                Text(
                                  "${order['first']['title']} × ${order['first']['qty']}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "${money(order['subtotal'] - order['discount'])} $currency",
                                style: theme.textTheme.labelMedium,
                              ),
                              Text(orderState(context, order['state'])),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GoldLines extends CustomPainter {
  const _GoldLines(this.direction);
  final TextDirection direction;
  @override
  void paint(Canvas c, Size size) {
    if (direction == TextDirection.ltr) {
      c.translate(size.width, 0);
      c.scale(-1, 1);
    }
    final pen = Paint()
      ..color = Seen.gold.withValues(alpha: .54)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .75;
    for (double i = 0; i < 24; i++) {
      c.drawPath(
        Path()
          ..moveTo(-5, 13 + i * 3.2)
          ..cubicTo(50, 102 - i * 2, 57, 5 + i, 126 - i * 2, -8),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_GoldLines old) => direction != old.direction;
}

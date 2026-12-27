part of '../../main.dart';

class InventoryTabs extends StatelessWidget {
  const InventoryTabs(this.current, this.select, {super.key});
  final int current;
  final ValueChanged<int>? select;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context);
    final titles = [
      s('منتجاتي', 'Products'),
      s('المخزون', 'Stock'),
      s('المستودعات', 'Warehouses'),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 16),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Semantics(
                selected: current == i,
                child: Container(
                  margin: EdgeInsets.symmetric(
                    horizontal: SeenStyle.glass(context) ? 3 : 0,
                  ),
                  decoration: SeenStyle.glass(context)
                      ? null
                      : BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 3,
                              color: i == current
                                  ? Seen.gold
                                  : t.colorScheme.outlineVariant,
                            ),
                          ),
                        ),
                  child: TextButton(
                    style: SeenStyle.button(
                      context,
                      i == current ? SeenSurface.primary : SeenSurface.control,
                      classic: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                      ),
                    )?.copyWith(
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 2),
                      ),
                    ),
                    onPressed: select == null ? null : () => select!(i),
                    child: Text(
                      titles[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: i == current
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StockTotals extends StatelessWidget {
  const StockTotals(this.row, {super.key});
  final RowData row;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), s = context.say;
    final totals = {
      s('المتاح', 'Available'): row['available'],
      s('المحجوز', 'Reserved'): row['reserved'],
      s('الإجمالي', 'Total'): row['quantity'] ?? row['balance'],
    };
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: SeenStyle.box(
        context,
        SeenSurface.row,
        corners: SeenCurve.field,
        classic: BoxDecoration(
          color: t.colorScheme.surfaceContainerLow,
          borderRadius: SeenRadius.card,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final e in totals.entries)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        e.key,
                        style: t.textTheme.labelMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            e.value.toString(),
                            style: t.textTheme.titleLarge?.copyWith(
                              fontWeight: e.key == totals.keys.first
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(row['base_unit'], style: t.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class StockPanel extends StatelessWidget {
  const StockPanel(this.row, this.action, {this.depot = false, super.key});
  final RowData row;
  final bool depot;
  final void Function(String, RowData)? action;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context), r = row;
    Widget button(String label, String key) => Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 3),
        ),
        onPressed: action == null ? null : () => action!(key, r),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
    return SeenPanel(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: SeenStyle.box(
                context,
                SeenSurface.chosen,
                corners: SeenCurve.field,
                classic: BoxDecoration(
                  color: Seen.gold.withValues(alpha: .22),
                  borderRadius: SeenRadius.card,
                ),
              ),
              child: Icon(
                depot ? Icons.warehouse_outlined : Icons.inventory_2_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    depot ? r['name'] : r['title'],
                    style: t.textTheme.titleMedium,
                  ),
                  Text(
                    depot
                        ? "${s('عدد الأصناف', 'Items')}  ·  ${r['count']}"
                        : "${s('المستودع', 'Warehouse')}  ·  ${r['warehouse']}",
                    style: t.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (depot)
              IconButton(
                tooltip: s('تعديل الاسم', 'Rename'),
                onPressed: action == null ? null : () => action!('rename', r),
                icon: const Icon(Icons.edit_outlined),
              ),
          ],
        ),
        if (depot) ...[
          if (r['units'].isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                s(
                  'المستودع فارغ. أضف أول منتج من صفحة المنتجات.',
                  'Empty warehouse. Add your first item in Products.',
                ),
              ),
            ),
          for (final u in r['units']) StockTotals(u),
          Row(
            children: [
              button(s('عرض المخزون', 'View stock'), 'stock'),
              const SizedBox(width: 8),
              button(s('المنتجات', 'Products'), 'products'),
            ],
          ),
        ] else ...[
          StockTotals(r),
          Row(
            children: [
              button(s('تعديل الرصيد', 'Adjust stock'), 'adjust'),
              const SizedBox(width: 8),
              button(s('سجل الحركات', 'History'), 'history'),
            ],
          ),
        ],
      ],
    );
  }
}

class StockControls extends StatelessWidget {
  const StockControls(
    this.page,
    this.action,
    this.search, {
    required this.depot,
    required this.selected,
    required this.status,
    super.key,
  });
  final RowData page;
  final void Function(String, RowData)? action;
  final TextEditingController search;
  final bool depot;
  final String status;
  final int? selected;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context);
    final filters = {
      'all': s('الكل', 'All'),
      'free': s('متاح', 'Available'),
      'held': s('محجوز', 'Reserved'),
      'empty': s('غير متاح', 'Unavailable'),
    };
    void submit() => action?.call('search', {'text': search.text.trim()});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    depot
                        ? s('المستودعات', 'Warehouses')
                        : s('المخزون', 'Stock'),
                    style: t.textTheme.titleLarge,
                  ),
                  Text(page['branch'], style: t.textTheme.bodySmall),
                ],
              ),
            ),
            if (depot)
              FilledButton.icon(
                onPressed: action == null ? null : () => action!('new', page),
                icon: const Icon(Icons.add),
                label: Text(s('مستودع جديد', 'New warehouse')),
              ),
          ],
        ),
        InventoryTabs(
          depot ? 2 : 1,
          action == null
              ? null
              : (i) => action!(['all', 'stock', 'depots'][i], page),
        ),
        if (!depot) ...[
          DropdownButtonFormField<int>(
            key: ValueKey(selected),
            borderRadius: SeenStyle.glass(context) ? SeenCurve.menu : null,
            initialValue: selected,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: s('المستودع', 'Warehouse'),
              prefixIcon: const Icon(Icons.warehouse_outlined),
            ),
            items: [
              DropdownMenuItem<int>(
                value: null,
                child: Text(s('كل المستودعات', 'All warehouses')),
              ),
              for (final w in page['warehouses'])
                DropdownMenuItem<int>(
                  value: w['id'],
                  child: Text(w['name'], overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: action == null
                ? null
                : (id) => action!('select', {'id': id}),
          ),
          const SizedBox(height: 12),
        ],
        SeenSearchField(
          controller: search,
          enabled: action != null,
          maxLength: depot ? 100 : 80,
          hint: depot
              ? s('ابحث باسم المستودع', 'Search warehouses')
              : s('اسم المنتج أو رمزه', 'Product name or SKU'),
          onSubmitted: (_) => submit(),
          onClear: submit,
        ),
        if (!depot)
          SeenFilters(
            filters,
            selected: status,
            onSelect: action == null
                ? null
                : (key) => action!('status', {'key': key}),
          ),
        const SizedBox(height: 14),
      ],
    );
  }
}

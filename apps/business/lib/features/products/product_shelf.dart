part of '../../main.dart';

class ProductShelf extends StatelessWidget {
  const ProductShelf({
    super.key,
    required this.data,
    required this.offers,
    required this.search,
    this.settled = true,
    required this.query,
    required this.filter,
    required this.busy,
    required this.onSearch,
    required this.onFilter,
    required this.onAction,
    required this.onNew,
    required this.onCatalog,
    required this.onWarehouses,
    required this.warehouse,
  });
  final RowData data;

  /// The loaded pages of offers. [data] is what came with the first one.
  final List<RowData> offers;

  /// False while the offers of another question are on their way.
  final bool settled;
  final TextEditingController search;
  final String query, filter;
  final bool busy;
  final int? warehouse;
  final ValueChanged<String> onFilter, onSearch;
  final void Function(String, RowData) onAction;
  final VoidCallback onNew, onCatalog, onWarehouses;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context);
    final drafts = (data['drafts'] as List)
        .where(
          (d) =>
              (warehouse == null ||
                  d['warehouse_id'].toString() == warehouse.toString()) &&
              d['name'].toString().toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
    final filters = {
      'all': s('الكل', 'All'),
      'live': s('منشورة', 'Published'),
      'draft': s('مسودات', 'Drafts'),
      'paused': s('مخفية', 'Hidden'),
      'sold': s('غير متاحة', 'Unavailable'),
      'archive': s('مؤرشفة', 'Archived'),
    };
    final items = filter == 'draft' ? drafts : offers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s('المنتجات', 'Products'),
                style: t.textTheme.titleLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: busy ? null : onNew,
              icon: const Icon(Icons.add),
              label: Text(s('إضافة منتج', 'Add product')),
            ),
          ],
        ),
        if (warehouse == null)
          InventoryTabs(
            0,
            busy
                ? null
                : (i) {
                    if (i == 2) {
                      onWarehouses();
                    } else {
                      onFilter(i == 1 ? 'stock' : 'all');
                    }
                  },
          )
        else
          const SizedBox(height: SeenSpace.m),
        SeenSearchField(
          controller: search,
          maxLength: 80,
          hint: s('اسم المنتج أو رمزه', 'Product name or SKU'),
          onSubmitted: busy ? null : onSearch,
          onClear: () => onSearch(''),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: SeenSpace.s),
          child: SeenFilters(
            {
              for (final f in filters.entries)
                f.key: f.key == 'draft' && drafts.isNotEmpty
                    ? '${f.value} (${drafts.length})'
                    : f.value,
            },
            selected: filter,
            onSelect: busy ? null : onFilter,
          ),
        ),
        if (items.isEmpty && settled) ...[
          const SizedBox(height: SeenSpace.l),
          const Icon(Icons.inventory_2_outlined, size: 38),
          const SizedBox(height: 10),
          Text(
            query.isNotEmpty
                ? s('لا توجد نتائج مطابقة', 'No matches')
                : filter == 'draft'
                ? s(
                    'ستظهر هنا مسوداتك الخاصة بهذا الفرع.',
                    'Your branch drafts will appear here.',
                  )
                : filter == 'all'
                ? s('ابدأ بإضافة منتجك الأول.', 'Add your first product.')
                : s(
                    'لا توجد منتجات في هذه القائمة.',
                    'No products in this list.',
                  ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: SeenSpace.l),
        ],
        if (filter == 'draft')
          for (final d in drafts)
            SeenRow(
              child: ListTile(
              leading: const SeenSymbol(Icons.edit_note),
              title: Text(
                d['name'] == ''
                    ? s('مسودة دون اسم', 'Untitled draft')
                    : d['name'],
              ),
              subtitle: Text(s('متابعة التعديل', 'Continue editing')),
              onTap: busy ? null : () => onAction('draft', d),
              trailing: IconButton(
                tooltip: s('حذف المسودة', 'Delete draft'),
                icon: const Icon(Icons.delete_outline),
                onPressed: busy ? null : () => onAction('discard', d),
              ),
            ),
            )
        else
          for (final o in items)
            ProductListing(
              key: ValueKey(o['id']),
              item: o,

              onSelect: busy ? null : (action) => onAction(action, o),
            ),
        if (filter == 'all' && data['products'].isNotEmpty)
          OutlinedButton.icon(
            onPressed: busy ? null : onCatalog,
            icon: const Icon(Icons.library_add_outlined),
            label: Text(s('إضافة منتج من الكتالوج', 'Add from catalog')),
          ),
      ],
    );
  }
}

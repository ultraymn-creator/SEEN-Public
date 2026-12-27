part of '../../main.dart';

class ProductListing extends StatelessWidget {
  const ProductListing({super.key, required this.item, required this.onSelect});
  final RowData item;

  final ValueChanged<String>? onSelect;
  @override
  Widget build(BuildContext context) {
    final o = item, t = Theme.of(context), s = context.say;
    final archived = o['archived_at'] != null,
        live = o['active'] == 1,
        short = o['available'] < o['minimum'];
    final actions = {
      'view': s('معاينة العميل', 'Customer preview'),
      if (!archived) ...{
        'edit': s('تعديل المنتج', 'Edit product'),
        if (o['editable'] == true)
          'copy': s('نسخ كمنتج جديد', 'Duplicate as new'),
        'adjust': s('تعديل الرصيد', 'Adjust stock'),
        'toggle': live
            ? s('إخفاء المنتج', 'Hide product')
            : s('إظهار المنتج', 'Show product'),
        'archive': s('أرشفة المنتج', 'Archive'),
      } else
        'restore': s('استعادة كمنتج مخفي', 'Restore as hidden'),
      'remove': s('حذف المنتج', 'Delete product'),
    };
    return SeenPanel(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => onSelect?.call('view'),
              child: ProductThumb(o['image']),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    o['title'] ?? o['sku'],
                    style: t.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    "${displayPrice(o['price_minor'])} ${o['currency']} / ${o['unit']}",
                    style: t.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: SeenSpace.xs,
                    runSpacing: SeenSpace.xs,
                    children: [
                      SeenTag(
                        archived
                            ? s('مؤرشف', 'Archived')
                            : !live
                            ? s('مخفي', 'Hidden')
                            : short
                            ? s('رصيد غير كافٍ', 'Low stock')
                            : s('منشور', 'Published'),
                      ),
                      if (!archived &&
                          o['editable'] == true &&
                          o['category_id'] == null)
                        SeenTag(
                          s('حدّد القسم', 'Choose a section'),
                          strong: true,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              enabled: onSelect != null,
              onSelected: onSelect,
              icon: const Icon(Icons.more_horiz),
              itemBuilder: (_) => [
                for (final a in actions.entries) ...[
                  if (a.key == 'remove') const PopupMenuDivider(),
                  PopupMenuItem(
                    value: a.key,
                    child: Row(
                      children: [
                        Icon(
                          switch (a.key) {
                            'remove' => Icons.delete_outline,
                            'toggle' =>
                              live
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            'edit' => Icons.edit_outlined,
                            'copy' => Icons.copy,
                            'adjust' => Icons.inventory_2_outlined,
                            'view' => Icons.preview_outlined,
                            'archive' => Icons.archive_outlined,
                            _ => Icons.restore,
                          },
                          color: a.key == 'remove' ? t.colorScheme.error : null,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            a.value,
                            style: TextStyle(
                              color: a.key == 'remove'
                                  ? t.colorScheme.error
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const Divider(height: SeenSpace.l),
        Row(
          children: [
            const Icon(Icons.warehouse_outlined, size: 19),
            const SizedBox(width: 6),
            Expanded(child: Text(o['warehouse'])),
            Flexible(
              child: Text(
                "${s('متاح', 'Available')} ${o['available']} ${o['unit']}",
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final key in [if (!archived) 'edit', 'view'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      side: SeenStyle.glass(context)
                          ? null
                          : BorderSide(color: t.colorScheme.outlineVariant),
                    ),
                    onPressed: onSelect == null ? null : () => onSelect!(key),
                    child: Text(
                      key == 'view'
                          ? s('معاينة العميل', 'Preview')
                          : s('تعديل المنتج', 'Edit product'),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

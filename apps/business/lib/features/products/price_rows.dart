part of '../../main.dart';

class PriceRows extends StatefulWidget {
  const PriceRows(this.values, this.change, {super.key});
  final RowData values;
  final VoidCallback change;
  @override
  State<PriceRows> createState() => _PriceRowsState();
}

class _PriceRowsState extends State<PriceRows> {
  late final rows = [
    for (final r in (widget.values['tiers'] ?? '').toString().split(';'))
      if (r.isNotEmpty)
        [r.split(':').first, r.contains(':') ? r.split(':').last : ''],
  ];
  void sync() {
    widget.values['tiers'] = rows.map((r) => r.join(':')).join(';');
    widget.change();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.say;
    Widget field(int i, int j) => Expanded(
      child: TextFormField(
        key: ObjectKey(rows[i]),
        initialValue: rows[i][j],
        keyboardType: TextInputType.numberWithOptions(decimal: j == 1),
        maxLength: j == 0 ? 9 : 13,
        decoration: InputDecoration(
          labelText: j == 0
              ? s('من كمية', 'From qty')
              : s('سعر الوحدة', 'Unit price'),
          counterText: '',
          errorMaxLines: 3,
        ),
        onChanged: (v) {
          rows[i][j] = digits(v.trim());
          sync();
        },
        validator: (_) {
          final prev = i == 0
              ? widget.values[j == 0 ? 'minimum' : 'price'].toString()
              : rows[i - 1][j];
          final v = rows[i][j];
          if (j == 0) {
            if (!RegExp(r'^[0-9]{1,9}$').hasMatch(v) ||
                (int.tryParse(v) ?? 0) <= (int.tryParse(prev) ?? 0))
              return s('زد الكمية', 'Increase quantity');
          } else if (productPrice(v) == null ||
              productPrice(v)! >= (productPrice(prev) ?? 0))
            return s('أدخل سعرًا أقل', 'Use a lower price');
          return null;
        },
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s('أسعار الجملة', 'Bulk prices'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          s(
            'اختياري · زِد الكمية وخفّض سعر الوحدة لكل شريحة.',
            'Optional · Increase quantity and reduce unit price for each tier.',
          ),
        ),
        for (int i = 0; i < rows.length; i++)
          Padding(
            key: ObjectKey(rows[i]),
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                field(i, 0),
                const SizedBox(width: 8),
                field(i, 1),
                IconButton(
                  tooltip: s('حذف الشريحة', 'Remove tier'),
                  onPressed: () => setState(() {
                    rows.removeAt(i);
                    sync();
                  }),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          ),
        if (rows.length < 40)
          TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(s('إضافة شريحة سعرية', 'Add price tier')),
            onPressed: () => setState(() {
              rows.add(['', '']);
              sync();
            }),
          ),
      ],
    );
  }
}

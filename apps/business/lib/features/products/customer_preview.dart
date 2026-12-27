part of '../../main.dart';

class CustomerPreview extends StatefulWidget {
  const CustomerPreview({
    super.key,
    required this.item,
    required this.photos,
    required this.location,
  });
  final RowData item, location;
  final List photos;
  @override
  State<CustomerPreview> createState() => _CustomerPreviewState();
}

class _CustomerPreviewState extends State<CustomerPreview> {
  late int count = int.parse(widget.item['minimum'].toString());
  @override
  Widget build(BuildContext context) {
    final s = context.say,
        t = Theme.of(context),
        o = widget.item,
        place = widget.location,
        unit = o['unit'];
    final minQty = int.parse(o['minimum'].toString());
    final free = int.parse((o['available'] ?? o['quantity']).toString());
    final currency = o['currency'] ?? 'YER';
    final basePrice = productPrice(o['price'].toString())!;
    final tiers = [
      for (final row in (o['tiers'] ?? '').toString().split(';'))
        if (row.isNotEmpty) row.split(':'),
    ];
    var price = basePrice;
    for (final row in tiers) {
      if (count >= int.parse(row[0])) price = productPrice(row[1])!;
    }
    final available = free >= minQty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.photos.isNotEmpty) ...[
          SizedBox(
            height: MediaQuery.sizeOf(context).height * .35,
            child: PageView.builder(
              itemCount: widget.photos.length,
              itemBuilder: (c, i) => Stack(
                alignment: AlignmentDirectional.bottomEnd,
                children: [
                  Positioned.fill(
                    child: InteractiveViewer(
                      maxScale: 4,
                      child: ProductImage(widget.photos[i]),
                    ),
                  ),
                  if (widget.photos.length > 1)
                    Chip(label: Text('${i + 1} / ${widget.photos.length}')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          o['name'] ?? o['title'] ?? o['sku'],
          style: t.textTheme.headlineMedium,
        ),
        Text(
          '${displayPrice(basePrice)} $currency / $unit',
          style: t.textTheme.titleLarge,
        ),
        Text(
          available ? s('متوفر', 'In stock') : s('غير متوفر', 'Unavailable'),
        ),
        const SizedBox(height: 12),
        SeenRow(
          kind: SeenSurface.card,
          child: ListTile(
            tileColor: SeenStyle.glass(context)
                ? null
                : t.colorScheme.surfaceContainer,
            shape: SeenStyle.glass(context)
                ? null
                : const RoundedRectangleBorder(borderRadius: SeenRadius.card),
            leading: const SeenSymbol(Seen.shop),
            title: Text(place['seller']),
            subtitle: Text(
              [place['branch'], place['area']].whereType<String>().join(' · '),
            ),
          ),
        ),
        if ((o['description'] ?? '').isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            s('عن المنتج', 'About the product'),
            style: t.textTheme.titleMedium,
          ),
          SelectableText(
            o['description']
                .toString()
                .replaceAll(RegExp(r'<[^>]*>'), '')
                .trim(),
          ),
        ],
        const SizedBox(height: 16),
        Text(s('الحد الأدنى: $minQty $unit', 'Minimum: $minQty $unit')),
        for (final row in tiers)
          SeenRow(
            child: ListTile(
              title: Text(s('من ${row[0]} $unit', 'From ${row[0]} $unit')),
              subtitle: Text('${row[1]} $currency / $unit'),
              onTap: () => setState(() => count = int.parse(row.first)),
            ),
          ),
        const Divider(height: 30),
        Text(
          s('تجربة الكمية والسعر', 'Check quantity and price'),
          style: t.textTheme.titleMedium,
        ),
        Row(
          children: [
            IconButton(
              tooltip: s('تقليل', 'Reduce'),
              onPressed: count <= minQty ? null : () => setState(() => count--),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$count'),
            IconButton(
              tooltip: s('زيادة', 'Increase'),
              onPressed: count >= free ? null : () => setState(() => count++),
              icon: const Icon(Icons.add_circle_outline),
            ),
            Expanded(
              child: Text(
                count > free
                    ? s('الكمية غير متاحة', 'Unavailable quantity')
                    : '${displayPrice(price * count)} $currency',
                textAlign: TextAlign.end,
                style: t.textTheme.labelLarge,
              ),
            ),
          ],
        ),
        if (count != minQty)
          TextButton(
            onPressed: () => setState(() => count = minQty),
            child: Text(s('العودة للحد الأدنى', 'Reset quantity')),
          ),
      ],
    );
  }
}

/// The product as a customer sees it, as a page.
class CustomerPreviewPage extends StatelessWidget {
  const CustomerPreviewPage(this.item, this.location, {super.key});
  final RowData item, location;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.say('معاينة العميل', 'Customer preview')),
    ),
    body: SafeArea(
      child: SeenBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(SeenSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (item['active'] != 1 || location['visible'] != true)
                Text(
                  context.say(
                    'هذا المنتج غير ظاهر للعملاء حاليًا',
                    'Currently hidden from customers',
                  ),
                ),
              CustomerPreview(
                item: item,
                photos: item['images'],
                location: location,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

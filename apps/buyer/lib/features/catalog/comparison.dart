import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/discovery_api.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/catalog/saved_offers.dart';
import 'package:seen_buyer/features/catalog/heart.dart';
import 'package:seen_buyer/features/catalog/product_card.dart';
import 'package:seen_buyer/features/stores/kept_page.dart';

/// Up to four offers side by side. Prices compare only for the same unit.
class OfferComparison extends StatelessWidget {
  const OfferComparison(this.items, {super.key});
  final List<Offer> items;
  @override
  Widget build(BuildContext context) {
    final say = context.say, t = Theme.of(context);
    final lowest = items
        .map((o) => double.tryParse(o.price.replaceAll(',', '')))
        .toList();
    final sameUnit = items.map((o) => o.unit).toSet().length == 1;
    final best = sameUnit && items.length > 1 && !lowest.contains(null)
        ? lowest.cast<double>().reduce((a, b) => a < b ? a : b)
        : null;
    Widget cell(Widget child) => SizedBox(
      width: 164,
      child: Padding(padding: const EdgeInsets.all(8), child: child),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!sameUnit)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              say(
                'وحدات البيع مختلفة. راجع محتوى كل وحدة قبل مقارنة السعر.',
                'Selling units differ. Check what each unit contains before comparing prices.',
              ),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SeenRow(
            kind: SeenSurface.card,
            inside: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final o in items) cell(ProductTile(o))],
                ),
                for (final (label, value) in <(String, Widget Function(int))>[
                  (
                    say('سعر الوحدة', 'Unit price'),
                    (i) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${context.money(items[i].price, items[i].currency)} / ${items[i].unit}',
                          style: t.textTheme.titleMedium,
                        ),
                        if (best != null && lowest[i] == best)
                          SeenTag(
                            say('الأقل سعرًا', 'Lowest price'),
                            strong: true,
                          ),
                      ],
                    ),
                  ),
                  (
                    say('سعر الجملة', 'Wholesale price'),
                    (i) => Text(
                      items[i].bulk == null
                          ? say('لا يوجد', 'None')
                          : say(
                              '${context.money(items[i].bulk!.price, items[i].currency)} من ${items[i].bulk!.minimum}',
                              '${context.money(items[i].bulk!.price, items[i].currency)} from ${items[i].bulk!.minimum}',
                            ),
                    ),
                  ),
                  (
                    say('أقل طلب', 'Minimum order'),
                    (i) => Text('${items[i].minimum} ${items[i].unit}'),
                  ),
                  (
                    say('المتجر والفرع', 'Store and branch'),
                    (i) => Text('${items[i].seller}\n${items[i].branch}'),
                  ),
                  (
                    say('التوفر', 'Availability'),
                    (i) => Text(
                      items[i].available
                          ? say('متوفر', 'In stock')
                          : say('غير متوفر', 'Unavailable'),
                    ),
                  ),
                ]) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                    child: Text(label, style: t.textTheme.bodySmall),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < items.length; i++) cell(value(i)),
                    ],
                  ),
                ],
                Row(
                  children: [
                    for (final o in items)
                      cell(
                        OutlinedButton(
                          onPressed: () => toggleCompare(context, o.id),
                          child: Text(say('إزالة', 'Remove')),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Widget compareChoice(BuildContext context, String id) => ListenableBuilder(
  listenable: Saved.instance,
  builder: (c, _) {
    final on = Saved.instance.comparison.contains(id);
    return TextButton.icon(
      onPressed: () => toggleCompare(c, id),
      icon: Icon(on ? Icons.check_circle : Icons.compare_arrows),
      label: Text(
        on ? c.say('ضمن المقارنة', 'Comparing') : c.say('قارن', 'Compare'),
      ),
    );
  },
);
Widget compareButton(BuildContext context) => ListenableBuilder(
  listenable: Saved.instance,
  builder: (c, _) {
    final n = Saved.instance.comparison.length;
    return IconButton(
      onPressed: () => c.open(const KeptPage(comparing: true)),
      tooltip: c.say('المقارنة', 'Compare'),
      icon: Badge(
        isLabelVisible: n > 0,
        label: Text('$n'),
        backgroundColor: Seen.gold,
        textColor: Seen.ink,
        child: const Icon(Icons.compare_arrows),
      ),
    );
  },
);

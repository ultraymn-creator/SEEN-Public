import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/discovery_api.dart';
import 'package:seen_buyer/core/live_view.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/catalog/product_card.dart';
import 'package:seen_buyer/features/catalog/sales_card.dart';
import 'package:seen_buyer/features/inbox/private_page.dart';
import 'package:seen_buyer/features/stores/store_controllers.dart';
import 'package:seen_buyer/features/stores/store_widgets.dart';
import 'package:seen_buyer/features/stores/stores_page.dart';

class StorePage extends StatefulWidget {
  const StorePage(this.id, {super.key});
  final String id;
  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  late final work = StoreController(widget.id);
  final search = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    work.speak(context.language);
  }

  @override
  void dispose() {
    work.dispose();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: work,
    builder: (context, _) {
      final say = context.say, list = work.list, store = work.store;
      // One notice is enough when both reads failed for the same reason.
      final error = store.error ?? (list.loaded ? list.error : null);
      return BrowseFrame(
        title: say('المتجر', 'Store'),
        busy: list.busy || store.busy,
        onRefresh: work.refresh,
        children: work.gone
            ? [
                SeenNotice(
                  SeenStatus.empty,
                  emptyLabel: say(
                    'لم يعد هذا المتجر متاحًا',
                    'Store no longer available',
                  ),
                ),
              ]
            : [
                if (error != null && (store.value != null || list.loaded))
                  SeenStale(error, retry: work.refresh),
                if (store.value case final shop?) ...header(shop),
                SeenSearchField(
                  controller: search,
                  onChanged: work.search,
                  onSubmitted: (v) => work.search(v, now: true),
                  onClear: () => work.search(''),
                  hint: say('ابحث داخل المتجر', 'Search this store'),
                ),
                const SizedBox(height: 6),
                OfferGrid(list.items),
                if (list.empty)
                  SeenNotice(
                    SeenStatus.empty,
                    emptyLabel: work.query.isNotEmpty
                        ? say('لا توجد نتائج مطابقة', 'No matches')
                        : say(
                            'لا توجد عروض منشورة هنا',
                            'No published offers here',
                          ),
                  ),
                PageEnd(
                  list,
                  label: say('عرض المزيد', 'Load more'),
                  retry: work.refresh,
                ),
              ],
      );
    },
  );

  List<Widget> header(Shop shop) {
    final t = Theme.of(context), say = context.say;
    return [
      SeenInkCard(
        child: LayoutBuilder(
          builder: (context, box) {
            final about = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ShopAvatar(shop, size: 58),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        shop.name,
                        style: t.textTheme.titleLarge!.copyWith(
                          color: Seen.paper,
                        ),
                      ),
                    ),
                  ],
                ),
                if (shop.rating case final rating?)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: StoreRating(rating, color: Seen.gold),
                  ),
                if (shop.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      shop.description,
                      style: t.textTheme.bodyMedium!.copyWith(
                        color: Seen.paper,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SeenSpace.s,
                    ),
                  ),
                  onPressed: () => context.open(
                    PrivatePage('chat', shop: shop.id, name: shop.name),
                  ),
                  icon: const Icon(Icons.chat_outlined),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      say('مراسلة المتجر', 'Message store'),
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            );
            // Side by side while the words have room, else one under the other.
            final room =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            if (room < 240) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  about,
                  const SizedBox(height: 14),
                  SalesCard(shop.sales),
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: about),
                  const SizedBox(width: SeenSpace.l),
                  Expanded(child: StoreSalesCard(shop.sales)),
                ],
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 14),
      if (shop.branches.length == 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: SeenRow(
            gap: 0,
            inside: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${shop.branches.first.name} · ${shop.branches.first.area}',
                  ),
                ),
              ],
            ),
          ),
        )
      else if (shop.branches.length > 1) ...[
        Text(say('الفروع', 'Branches'), style: t.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (id, name) in [
              (null, say('كل الفروع', 'All branches')),
              for (final b in shop.branches) (b.id, '${b.name} · ${b.area}'),
            ])
              ChoiceChip(
                label: Text(name),
                selected: work.branch == id,
                onSelected: (_) => work.choose(id),
              ),
          ],
        ),
        const SizedBox(height: 14),
      ],
    ];
  }
}

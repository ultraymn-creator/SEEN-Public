import '../stores/store_widgets.dart';

import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import '../../core/discovery_api.dart';
import '../../core/words.dart';
import '../stores/store_page.dart';
import '../stores/stores_page.dart';
import 'market_controller.dart';
import 'product_card.dart';
import 'refine.dart';
import 'sales_card.dart';

/// Home, and the products of one section. Home keeps its search, chosen
/// section, filters and position while other tabs are open.
class MarketView extends StatefulWidget {
  const MarketView({
    super.key,
    required this.category,
    required this.controller,
    required this.choose,
  });

  /// Null on Home.
  final Department? category;
  final ScrollController? controller;
  final ValueChanged<Department> choose;
  @override
  State<MarketView> createState() => _MarketViewState();
}

class _MarketViewState extends State<MarketView> {
  late final market = MarketController(widget.category);
  final _input = TextEditingController();
  final _local = ScrollController();

  ScrollController get scroll => widget.controller ?? _local;
  String tr(String ar, String en) => context.say(ar, en);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    market.speak(context.language);
  }

  @override
  void dispose() {
    market.dispose();
    _input.dispose();
    _local.dispose();
    super.dispose();
  }

  void toTop() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void search(String text, {bool now = false}) {
    toTop();
    market.search(text, now: now);
  }

  void select(String value) {
    FocusManager.instance.primaryFocus?.unfocus();
    toTop();
    market.select(value);
  }

  void clear() {
    _input.clear();
    toTop();
    market.clear();
  }

  Future<void> chooseArea() async {
    final value = await seenSheet<String>(
      context,
      (_) => AreaSheet(market.sections.zones, market.prefs.area.value),
    );
    if (value != null) market.prefs.choose(value.isEmpty ? null : value);
  }

  Future<void> refine() async {
    final value = await seenSheet<Map<String, String>>(
      context,
      (_) => Refine({
        ...market.filters,
        'zone_id': ?market.prefs.area.value,
      }, market.sections.zones),
    );
    if (!mounted || value == null) return;
    toTop();
    market.refine(value);
  }

  Widget searchBox() => SeenSearchField(
    controller: _input,
    hint: tr('ابحث عن منتج أو متجر', 'Search products or stores'),
    onChanged: search,
    onSubmitted: (s) => search(s, now: true),
    onClear: () => search(''),
    trailing: IconButton(
      onPressed: refine,
      iconSize: 18,
      tooltip: tr('ترتيب وتصفية', 'Sort and filter'),
      icon: Badge(
        isLabelVisible: market.filters.isNotEmpty,
        label: Text('${market.filters.length}'),
        backgroundColor: Seen.gold,
        textColor: Seen.ink,
        child: const Icon(Icons.tune_rounded),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: market, builder: (c, _) => page(c));

  Widget page(BuildContext context) {
    final margin = SeenWindow.of(context).margin;
    final labels = market.sectionLabels;
    final ready = labels != null || market.sections.error != null;
    return SeenBody(
      width: SeenSize.wide,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: margin),
            child: market.home
                ? Row(
                    children: [
                      Semantics(
                        button: true,
                        label: tr('سين، بداية الرئيسية', 'SEEN, start of Home'),
                        child: InkResponse(
                          onTap: () => select(MarketController.start),
                          child: SizedBox.square(
                            dimension: SeenSize.tap,
                            child: Center(child: Seen.logo(38)),
                          ),
                        ),
                      ),
                      const SizedBox(width: SeenSpace.xs),
                      Expanded(child: searchBox()),
                    ],
                  )
                : searchBox(),
          ),
          if (market.home)
            MarketSectionStrip(
              ready: ready,
              selected: market.pick,
              margin: margin,
              entries: [
                (MarketController.all, tr('الكل', 'All')),
                (MarketController.start, tr('الرئيسية', 'Home')),
                ...?labels,
              ],
              onSelect: select,
              retry: market.sections.error == null
                  ? null
                  : market.sections.load,
            ),
          Expanded(
            child: MarketContentReveal(
              ready: !market.home || ready,
              home: market.home,
              child: SeenRefresh(
                onRefresh: market.refresh,
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: (n) {
                    if (n.depth == 0 &&
                        n.metrics.axis == Axis.vertical &&
                        (n.scrollDelta ?? 0) > 0 &&
                        n.metrics.extentAfter < 480 &&
                        market.products.error == null)
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) market.more();
                      });
                    return false;
                  },
                  child: LayoutBuilder(
                    builder: (context, bounds) => ListView(
                      controller: scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        4,
                        margin,
                        24 + SeenStyle.under(context),
                      ),
                      children: content(bounds.maxWidth - margin * 2),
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

  List<Widget> content(double width) {
    final columns = SeenWindow.columns(
      context,
      width,
      minimum: OfferGrid.cell,
      gap: SeenSpace.s,
    );
    final section = market.category, products = market.products;
    final results = products.items, error = products.error;
    final narrowed = market.narrowed;
    final children = section == null
        ? const <Department>[]
        : market.sections.under(section);
    return [
      if (market.home)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: SalesCard(market.sales.value),
        ),
      if (children.isNotEmpty && !narrowed)
        _Strip([
          for (final c in children)
            _SectionTile(c, onTap: () => widget.choose(c)),
        ]),
      areaRow(),
      if (market.opening) ...discover(),
      SeenHeading(
        narrowed
            ? tr('النتائج', 'Results')
            : section != null
            ? tr('منتجات ${section.name}', '${section.name} products')
            : market.pick == MarketController.all
            ? tr('كل المنتجات', 'All products')
            : tr('أحدث المنتجات', 'Latest products'),
        action: tr('مسح الكل', 'Clear all'),
        onAction: narrowed ? clear : null,
      ),
      quick(),
      if (products.loaded && error != null && !market.moreFailed)
        SeenStale(error, retry: market.retry),
      if (products.empty) ...nothing(section),
      for (var i = 0; i < results.length; i += columns)
        OfferGrid(results.sublist(i, (i + columns).clamp(0, results.length))),
      if (error != null &&
          !products.growing &&
          (!products.loaded || market.moreFailed))
        SeenNotice.failed(error, retry: market.retry)
      else if (products.waiting || products.growing)
        SeenLoading(compact: results.isNotEmpty)
      else if (products.next != null)
        Padding(
          padding: const EdgeInsets.only(top: SeenSpace.l),
          child: OutlinedButton(
            onPressed: market.more,
            child: Text(tr('عرض المزيد', 'Load more')),
          ),
        ),
    ];
  }

  List<Widget> nothing(Department? section) => [
    SeenNotice(
      SeenStatus.empty,
      emptyLabel: market.narrowed || market.prefs.area.value != null
          ? tr(
              'لا توجد نتائج مطابقة. جرّب كلمة أخرى أو وسّع المنطقة أو التصفية.',
              'No matches. Try another term, a wider area or fewer filters.',
            )
          : section != null
          ? tr(
              'لا توجد منتجات منشورة في ${section.name} حتى الآن',
              'No published products in ${section.name} yet',
            )
          : tr('لا توجد منتجات منشورة حاليًا', 'No published products yet'),
    ),
    if (market.prefs.area.value != null)
      Center(
        child: OutlinedButton(
          onPressed: () => market.prefs.choose(null),
          child: Text(tr('ابحث في كل المناطق', 'Search all areas')),
        ),
      ),
  ];

  Widget areaRow() {
    final zones = market.sections.zones;
    if (zones.isEmpty) return const SizedBox.shrink();
    final area = zones
        .where((z) => z.id == market.prefs.area.value)
        .firstOrNull
        ?.name;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: SeenStyle.glass(context)
            ? null
            : TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: chooseArea,
        icon: const Icon(Icons.location_on_outlined),
        label: Text(
          area == null
              ? tr('تتسوق من كل المناطق', 'Shopping in all areas')
              : tr('تتسوق في $area', 'Shopping in $area'),
        ),
      ),
    );
  }

  List<Widget> discover() => [
    if (market.recent.value case final recent? when recent.isNotEmpty) ...[
      SeenHeading(tr('شاهدتها مؤخرًا', 'Recently viewed')),
      _Strip([
        for (final o in recent) SizedBox(width: 138, child: ProductTile(o)),
      ]),
    ],
    if (market.stores.value case final shops? when shops.isNotEmpty) ...[
      SeenHeading(
        tr('المتاجر', 'Stores'),
        action: tr('عرض الكل', 'See all'),
        onAction: () => context.open(const StoresPage()),
      ),
      _Strip([
        for (final row in shops)
          SizedBox(
            width: 86,
            child: InkWell(
              borderRadius: Seen.radius,
              onTap: () => context.open(StorePage(row.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShopAvatar(row, size: 62),
                    const SizedBox(height: 6),
                    Text(
                      row.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ]),
    ],
  ];

  /// One-tap choices. A price range shows here once it is set in the sheet.
  Widget quick() {
    final filters = market.filters, set = market.set;
    final sort = filters['sort'];
    return Wrap(
      spacing: SeenSpace.s,
      children: [
        FilterChip(
          label: Text(tr('المتوفر فقط', 'In stock')),
          selected: filters.containsKey('available'),
          onSelected: (v) => set('available', v ? '1' : null),
        ),
        FilterChip(
          label: Text(tr('الأقل سعرًا', 'Lowest price')),
          selected: sort == 'asc',
          onSelected: (v) => set('sort', v ? 'asc' : null),
        ),
        if (sort == 'desc')
          FilterChip(
            label: Text(tr('الأعلى سعرًا', 'Highest price')),
            selected: true,
            onSelected: (_) => set('sort', null),
          ),
        for (final (key, ar, en) in [
          ('from', 'من', 'From'),
          ('to', 'إلى', 'To'),
        ])
          if (filters[key] case final value?)
            InputChip(
              label: Text('${tr(ar, en)} ${context.money(value)}'),
              onDeleted: () => set(key, null),
            ),
      ],
    );
  }
}

/// The header has the first part of the entrance. Results keep their scroll
/// position and never restart the entrance on a refresh or a tab change.
class MarketContentReveal extends StatelessWidget {
  const MarketContentReveal({
    super.key,
    required this.ready,
    required this.home,
    required this.child,
  });
  final bool ready, home;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!home) return child;
    if (!ready) return const SizedBox.shrink();
    if (SeenMotion.reduced(context)) return child;
    final total = SeenMotion.tab + SeenMotion.quick;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        SeenMotion.tab.inMicroseconds / total.inMicroseconds,
        1,
        curve: SeenMotion.enter,
      ),
      builder: (_, value, body) => IgnorePointer(
        ignoring: value == 0,
        child: Opacity(opacity: value, child: body),
      ),
      child: child,
    );
  }
}

/// Everything, the first page, then each main section the server publishes.
class MarketSectionStrip extends StatelessWidget {
  const MarketSectionStrip({
    super.key,
    required this.ready,
    required this.selected,
    required this.entries,
    required this.onSelect,
    required this.margin,
    this.retry,
  });
  final String selected;
  final bool ready;
  final List<(String, String)> entries;
  final ValueChanged<String> onSelect;
  final double margin;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), glass = SeenStyle.glass(context);
    // Reserve the row while loading, then reveal all its labels together.
    return IgnorePointer(
      ignoring: !ready,
      child: AnimatedOpacity(
        opacity: ready ? 1 : 0,
        duration: SeenMotion.of(context, SeenMotion.tab),
        curve: SeenMotion.enter,
        child: SizedBox(
          width: double.infinity,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: margin - 8),
            child: Row(
              children: [
                for (final (id, name) in entries)
                  Builder(
                    key: ValueKey(id),
                    builder: (item) => Semantics(
                      selected: id == selected,
                      button: true,
                      child: InkWell(
                        borderRadius: glass ? SeenCurve.control : null,
                        onTap: () {
                          onSelect(id);
                          // Brings the chosen name and its neighbours into view.
                          Scrollable.ensureVisible(
                            item,
                            alignment: .5,
                            alignmentPolicy:
                                id == MarketController.all ||
                                    id == MarketController.start
                                ? ScrollPositionAlignmentPolicy
                                      .keepVisibleAtStart
                                : ScrollPositionAlignmentPolicy.explicit,
                            duration: SeenMotion.of(item, SeenMotion.tab),
                            curve: SeenMotion.enter,
                          );
                        },
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 48,
                          ),
                          margin: glass
                              ? const EdgeInsets.symmetric(
                                  horizontal: 3,
                                  vertical: 5,
                                )
                              : EdgeInsets.zero,
                          padding: EdgeInsets.symmetric(
                            horizontal: glass ? 14 : 10,
                          ),
                          alignment: Alignment.center,
                          decoration: SeenStyle.box(
                            context,
                            id == selected
                                ? SeenSurface.primary
                                : SeenSurface.control,
                            corners: SeenCurve.control,
                            classic: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  width: 3,
                                  color: id == selected
                                      ? Seen.gold
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                          ),
                          child: Text(
                            name,
                            style: id == selected
                                ? t.textTheme.titleSmall!.copyWith(
                                    color: glass ? Seen.ink : null,
                                  )
                                : t.textTheme.bodyMedium!.copyWith(
                                    color: t.colorScheme.onSurfaceVariant,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (retry != null)
                  IconButton(
                    onPressed: retry,
                    tooltip: context.say(
                      'إعادة تحميل الأقسام',
                      'Reload sections',
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip(this.children);
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final child in children)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: SeenSpace.s),
            child: child,
          ),
      ],
    ),
  );
}

class _SectionTile extends StatelessWidget {
  const _SectionTile(this.section, {required this.onTap});
  final Department section;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      borderRadius: SeenRadius.card,
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              SeenDisc(
                radius: 23,
                color: t.colorScheme.surfaceContainer,
                ink: t.colorScheme.onSurface,
                child: Icon(seenDepartmentIcon(section.code), size: 21),
              ),
              const SizedBox(height: SeenSpace.xs),
              Text(
                section.name,
                style: t.textTheme.labelSmall,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Returns the chosen area, or an empty text for all of them.
class AreaSheet extends StatelessWidget {
  const AreaSheet(this.zones, this.selected, {super.key});
  final List<Region> zones;
  final String? selected;
  @override
  Widget build(BuildContext context) {
    final say = context.say;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              say('أين تريد أن تتسوق؟', 'Where do you want to shop?'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: SeenSpace.xs),
            Text(
              say(
                'نعرض منتجات الفروع في المنطقة المختارة. يُحفظ اختيارك على هذا الجهاز لك وحدك.',
                'Shows products from branches in this area. Your choice stays on this device, for you only.',
              ),
            ),
            const SizedBox(height: SeenSpace.s),
            for (final (id, name) in [
              ('', say('كل المناطق', 'All areas')),
              for (final z in zones) (z.id, z.name),
            ])
              SeenRow(
                kind: (selected ?? '') == id
                    ? SeenSurface.chosen
                    : SeenSurface.row,
                inside: const EdgeInsets.symmetric(horizontal: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    (selected ?? '') == id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(name),
                  onTap: () => Navigator.pop(context, id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

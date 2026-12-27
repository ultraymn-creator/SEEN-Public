import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import '../../core/discovery_api.dart';
import '../../core/words.dart';
import 'sections_controller.dart';

/// Main sections stay beside their groups, so any precise section is two taps
/// away. Searching looks through all levels at once.
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.scroll, required this.choose});
  final ScrollController scroll;
  final ValueChanged<Department> choose;
  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final input = TextEditingController();
  final sections = SectionsController();
  String query = '';
  String? selected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sections.speak(context.language);
  }

  @override
  void dispose() {
    sections.dispose();
    input.dispose();
    super.dispose();
  }

  void open(Department c) {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.choose(c);
  }

  void select(Department c) {
    if (c.id == selected) return;
    if (widget.scroll.hasClients) widget.scroll.jumpTo(0);
    setState(() => selected = c.id);
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: sections, builder: (c, _) => page(c));

  Widget page(BuildContext context) {
    final say = context.say, d = sections.data, error = sections.error;
    final roots = d?.under(null) ?? const <Department>[];
    final window = SeenWindow.of(context);
    return SeenBody(
      width: SeenSize.wide,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(window.margin, 0, window.margin, 6),
            child: SeenSearchField(
              controller: input,
              hint: say('ابحث في كل الأقسام', 'Search every section'),
              onChanged: (v) => setState(() => query = searchable(v)),
              onClear: () => setState(() => query = ''),
            ),
          ),
          if (d != null && error != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: window.margin),
              child: SeenStale(error, retry: sections.load),
            ),
          Expanded(
            child: d == null && error != null
                ? Center(child: SeenNotice.failed(error, retry: sections.load))
                : d == null
                ? const Align(
                    alignment: Alignment.topCenter,
                    child: SeenLoading(),
                  )
                : roots.isEmpty
                ? Center(
                    child: SeenNotice(
                      SeenStatus.empty,
                      emptyLabel: say(
                        'لا توجد أقسام منشورة حاليًا',
                        'No published categories yet',
                      ),
                    ),
                  )
                : query.isNotEmpty
                ? found(d)
                : browse(d, roots, window),
          ),
        ],
      ),
    );
  }

  Widget found(DirectoryData d) {
    final matches = d.categories
        .where((c) => searchable(c.name).contains(query))
        .toList();
    if (matches.isEmpty)
      return Align(
        alignment: Alignment.topCenter,
        child: SeenNotice(
          SeenStatus.empty,
          emptyLabel: context.say('لا يوجد قسم مطابق', 'No matching category'),
        ),
      );
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: SeenStyle.glass(context)
          ? EdgeInsets.fromLTRB(12, 0, 12, 24 + SeenStyle.under(context))
          : const EdgeInsets.only(bottom: 24),
      itemCount: matches.length,
      itemBuilder: (context, i) {
        final c = matches[i], path = d.path(c);
        return SeenRow(
          child: ListTile(
            leading: _Symbol(c.code),
            title: Text(c.name),
            subtitle: path.length == 1
                ? null
                : Text(path.take(path.length - 1).join(' / ')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () => open(c),
          ),
        );
      },
    );
  }

  Widget browse(DirectoryData d, List<Department> roots, SeenWindow window) {
    final current =
        roots.where((c) => c.id == selected).firstOrNull ?? roots.first;
    final wide = window.size.width >= 840;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: wide ? 208 : (window.tight ? 80 : 90),
          child: Container(
            margin: SeenStyle.glass(context)
                ? const EdgeInsetsDirectional.only(start: 6, top: 4)
                : EdgeInsets.zero,
            clipBehavior: SeenStyle.glass(context)
                ? Clip.antiAlias
                : Clip.none,
            decoration: SeenStyle.box(
              context,
              SeenSurface.card,
              corners: const BorderRadius.vertical(top: Radius.circular(20)),
              classic: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
              ),
            ),
            child: ListView(
              key: const PageStorageKey('sections'),
              padding: EdgeInsets.only(bottom: 24 + SeenStyle.under(context)),
              children: [
                for (final c in roots)
                  _MainSection(
                    c,
                    selected: c.id == current.id,
                    wide: wide,
                    onTap: () => select(c),
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SeenRefresh(
            onRefresh: sections.load,
            child: SeenEntrance(token: current.id, child: detail(d, current)),
          ),
        ),
      ],
    );
  }

  Widget detail(DirectoryData d, Department main) {
    final groups = d.under(main.id);
    return LayoutBuilder(
      builder: (context, bounds) {
        // Two columns of groups only when both stay comfortable.
        final columns = bounds.maxWidth >= 640 ? 2 : 1;
        final stacks = List.generate(columns, (_) => <Widget>[]);
        final weight = List.filled(columns, 0);
        for (final g in groups) {
          final leaves = d.under(g.id);
          final to = columns == 1 || weight[0] <= weight[1] ? 0 : 1;
          weight[to] += leaves.length + 2;
          stacks[to].add(_Group(g, leaves, open));
        }
        return ListView(
          controller: widget.scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            12,
            4,
            12,
            28 + SeenStyle.under(context),
          ),
          children: [
            _Cover(
              main,
              count: groups.fold(
                0,
                (sum, g) =>
                    sum + (d.under(g.id).isEmpty ? 1 : d.under(g.id).length),
              ),
              onTap: () => open(main),
            ),
            if (columns == 1)
              ...stacks.first
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Column(children: stacks[0])),
                  const SizedBox(width: SeenSpace.m),
                  Expanded(child: Column(children: stacks[1])),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _MainSection extends StatelessWidget {
  const _MainSection(
    this.section, {
    required this.selected,
    required this.wide,
    required this.onTap,
  });
  final Department section;
  final bool selected, wide;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final label = Text(
      section.name,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: (wide ? t.textTheme.bodyMedium! : t.textTheme.labelSmall!)
          .copyWith(fontWeight: selected ? FontWeight.w700 : null),
    );
    final icon = AnimatedContainer(
      duration: SeenMotion.of(context, SeenMotion.tab),
      curve: SeenMotion.enter,
      width: 38,
      height: 38,
      decoration: SeenStyle.box(
        context,
        selected ? SeenSurface.primary : SeenSurface.control,
        corners: SeenCurve.row,
        classic: BoxDecoration(
          color: selected ? Seen.gold : Colors.transparent,
          borderRadius: SeenRadius.card,
        ),
      ),
      child: Icon(
        seenDepartmentIcon(section.code),
        size: 21,
        color: selected ? Seen.ink : t.colorScheme.onSurface,
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected && !SeenStyle.glass(context)
            ? t.colorScheme.surface
            : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: wide
                ? Row(
                    children: [
                      icon,
                      const SizedBox(width: SeenSpace.s),
                      Expanded(child: label),
                    ],
                  )
                : Column(children: [icon, const SizedBox(height: 3), label]),
          ),
        ),
      ),
    );
  }
}

/// The chosen main section. Tapping it shows everything inside.
class _Cover extends StatelessWidget {
  const _Cover(this.section, {required this.count, required this.onTap});
  final Department section;
  final int count;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme, say = context.say;
    return SeenPress(
      child: SeenInkCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            PositionedDirectional(
              end: -14,
              top: -8,
              bottom: -8,
              child: FittedBox(
                child: Icon(
                  seenDepartmentIcon(section.code),
                  color: Seen.gold.withValues(alpha: .28),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.name,
                      style: t.titleLarge!.copyWith(color: Seen.paper),
                    ),
                    if (count > 0)
                      Text(
                        say(
                          '$count قسمًا تختار منها',
                          '$count sections to choose from',
                        ),
                        style: t.bodySmall!.copyWith(color: Seen.paper),
                      ),
                    const SizedBox(height: SeenSpace.s),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            say('كل المنتجات', 'All products'),
                            style: t.titleSmall!.copyWith(color: Seen.gold),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: Seen.gold,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.group, this.leaves, this.open);
  final Department group;
  final List<Department> leaves;
  final ValueChanged<Department> open;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: SeenSpace.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SeenRow(
            child: InkWell(
              borderRadius: SeenRadius.card,
              onTap: () => open(group),
              child: Container(
                constraints: const BoxConstraints(minHeight: SeenSize.tap),
                padding: EdgeInsets.symmetric(
                  horizontal: SeenStyle.glass(context) ? 8 : 0,
                ),
                child: Row(
                  children: [
                    _Symbol(group.code),
                    const SizedBox(width: SeenSpace.s),
                    Expanded(
                      child: Text(group.name, style: t.textTheme.titleMedium),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 13),
                  ],
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final leaf in leaves)
                ActionChip(label: Text(leaf.name), onPressed: () => open(leaf)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Symbol extends StatelessWidget {
  const _Symbol(this.code);
  final String code;
  @override
  Widget build(BuildContext context) => SeenDisc(
    radius: 17,
    color: Seen.gold.withValues(alpha: .34),
    ink: Theme.of(context).colorScheme.onSurface,
    kind: SeenSurface.chosen,
    child: Icon(seenDepartmentIcon(code), size: 17),
  );
}

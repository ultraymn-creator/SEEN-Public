part of '../../main.dart';

/// Chooses one precise section: by its main section, or by searching all.
class CategoryPicker extends StatefulWidget {
  const CategoryPicker(this.tree, {super.key, this.selected});
  final CategoryTree tree;
  final int? selected;
  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker> {
  final search = TextEditingController();
  late RowData? root = widget.tree.path(widget.selected).firstOrNull;
  String s(String ar, String en) => context.say(ar, en);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void back() {
    if (search.text.isNotEmpty) {
      setState(search.clear);
    } else {
      setState(() => root = null);
    }
  }

  Widget choice(RowData row, {String? detail}) => pane(
    chosen: row['id'] == widget.selected,
    ListTile(
      selected: row['id'] == widget.selected,
      title: Text(row['name']),
      subtitle: detail == null ? null : Text(detail),
      trailing: row['id'] == widget.selected ? const Icon(Icons.check) : null,
      onTap: () => Navigator.pop(context, row['id'] as int),
    ),
  );

  /// The list has no margin of its own, a pane keeps clear of the edges.
  Widget pane(Widget row, {bool chosen = false}) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: SeenStyle.glass(context) ? SeenSpace.m : 0,
    ),
    child: SeenRow(
      kind: chosen ? SeenSurface.chosen : SeenSurface.row,
      child: row,
    ),
  );

  List<Widget> rows() {
    final tree = widget.tree, open = root;
    if (search.text.trim().isNotEmpty) {
      final found = tree.search(search.text);
      return [
        if (found.isEmpty)
          SeenNotice(
            SeenStatus.empty,
            emptyLabel: s(
              'لا يوجد قسم بهذا الاسم. جرّب كلمة أعم.',
              'No section by that name. Try a broader word.',
            ),
          ),
        for (final row in found)
          choice(row, detail: tree.title(row['parent_id'])),
      ];
    }
    if (open == null)
      return [
        for (final row in tree.under(null))
          CategoryTree.precise(row)
              ? choice(row)
              : pane(ListTile(
                  leading: SeenSymbol(
                    seenDepartmentIcon('${row['code'] ?? ''}'),
                  ),
                  title: Text(row['name']),
                  subtitle: Text(
                    s(
                      '${tree.leaves(row['id']).length} قسمًا دقيقًا',
                      '${tree.leaves(row['id']).length} precise sections',
                    ),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                  onTap: () => setState(() => root = row),
                )),
      ];
    return [
      pane(
        ListTile(
          leading: const Icon(Icons.apps),
          title: Text(s('كل الأقسام الرئيسية', 'All main sections')),
          onTap: back,
        ),
      ),
      for (final row in tree.under(open['id']))
        if (CategoryTree.precise(row))
          choice(row)
        else ...[
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              SeenSpace.l,
              SeenSpace.l,
              SeenSpace.l,
              0,
            ),
            child: Text(
              row['name'],
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final leaf in tree.leaves(row['id'])) choice(leaf),
        ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = rows();
    return PopScope(
      canPop: root == null && search.text.isEmpty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(root?['name'] ?? s('قسم المنتج', 'Product section')),
        ),
        body: SafeArea(
          child: SeenBody(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: SeenSpace.l),
                  child: SeenSearchField(
                    controller: search,
                    hint: s('ابحث في كل الأقسام', 'Search all sections'),
                    onChanged: (_) => setState(() {}),
                    onClear: () => setState(() {}),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    key: ValueKey((root?['id'], search.text)),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.only(bottom: SeenSpace.xxl),
                    itemCount: items.length,
                    itemBuilder: (_, i) => items[i],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The required section field of a product form.
class CategoryField extends FormField<int> {
  CategoryField(
    CategoryTree tree, {
    super.key,
    super.initialValue,
    required ValueChanged<int> onPick,
  }) : super(
         validator: (id) => tree.accepts(id) ? null : '',
         builder: (field) {
           final context = field.context, s = context.say;
           final t = Theme.of(context), path = tree.path(field.value);
           return Padding(
             padding: const EdgeInsets.only(bottom: SeenSpace.l),
             child: Semantics(
               button: true,
               child: InkWell(
                 borderRadius: SeenRadius.card,
                 onTap: () async {
                   if (tree.rows.isEmpty) {
                     context.notice(
                       s(
                         'تعذر تحميل الأقسام. ارجع وحدّث القائمة.',
                         'Sections could not be loaded. Go back and refresh.',
                       ),
                     );
                     return;
                   }
                   final chosen = await context.go<int>(
                     CategoryPicker(tree, selected: field.value),
                   );
                   if (chosen == null || !field.mounted) return;
                   field.didChange(chosen);
                   field.validate();
                   onPick(chosen);
                 },
                 child: InputDecorator(
                   isEmpty: path.isEmpty,
                   decoration: InputDecoration(
                     labelText: s('قسم المنتج (إلزامي)', 'Section (required)'),
                     prefixIcon: Icon(
                       seenDepartmentIcon('${path.firstOrNull?['code'] ?? ''}'),
                     ),
                     suffixIcon: const Icon(Icons.expand_more),
                     errorText: field.hasError
                         ? s(
                             'حدّد القسم الدقيق للمنتج',
                             'Choose the precise section',
                           )
                         : null,
                   ),
                   child: path.isEmpty
                       ? null
                       : Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(path.last['name']),
                             if (path.length > 1)
                               Text(
                                 tree.title(path[path.length - 2]['id']),
                                 style: t.textTheme.bodySmall,
                               ),
                           ],
                         ),
                 ),
               ),
             ),
           );
         },
       );
}

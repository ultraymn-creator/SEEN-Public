import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/live_view.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/catalog/comparison.dart';
import 'package:seen_buyer/features/stores/store_controllers.dart';
import 'package:seen_buyer/features/stores/store_widgets.dart';

/// The frame shared by the stores, one store, favorites and the comparison.
class BrowseFrame extends StatelessWidget {
  const BrowseFrame({
    super.key,
    required this.title,
    required this.onRefresh,
    required this.busy,
    required this.children,
    this.comparing = false,
  });
  final String title;
  final Future<void> Function() onRefresh;
  final bool busy, comparing;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        if (!comparing) compareButton(context),
        IconButton(
          onPressed: busy ? null : onRefresh,
          tooltip: context.say('تحديث', 'Refresh'),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      bottom: !SeenStyle.glass(context),
      child: SeenBody(
        width: SeenSize.wide,
        child: SeenRefresh(
          onRefresh: onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              28 + SeenStyle.under(context),
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class StoresPage extends StatefulWidget {
  const StoresPage({super.key});
  @override
  State<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends State<StoresPage> {
  late final stores = StoresController()..ask();
  final search = TextEditingController();

  @override
  void dispose() {
    stores.dispose();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: stores,
    builder: (context, _) {
      final say = context.say, list = stores.list;
      return BrowseFrame(
        title: say('المتاجر', 'Stores'),
        busy: list.busy,
        onRefresh: stores.refresh,
        children: [
          SeenSearchField(
            controller: search,
            onChanged: stores.search,
            onSubmitted: (v) => stores.search(v, now: true),
            onClear: () => stores.search(''),
            hint: say('ابحث باسم المتجر', 'Search stores'),
          ),
          const SizedBox(height: 6),
          if (list.loaded && list.error != null)
            SeenStale(list.error!, retry: stores.refresh),
          for (final shop in list.items) StoreRow(shop),
          if (list.empty)
            SeenNotice(
              SeenStatus.empty,
              emptyLabel: stores.query.isNotEmpty
                  ? say('لا توجد نتائج مطابقة', 'No matches')
                  : say(
                      'لا توجد متاجر منشورة حاليًا',
                      'No stores published yet',
                    ),
            ),
          PageEnd(list, label: say('عرض المزيد', 'Load more')),
        ],
      );
    },
  );
}

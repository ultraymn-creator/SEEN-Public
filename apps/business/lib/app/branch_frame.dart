part of '../main.dart';

class BranchFrame extends StatelessWidget {
  const BranchFrame({
    super.key,
    required this.shop,
    required this.branch,
    required this.owner,
    required this.alerts,
    this.unread = 0,
    required this.pages,
    required this.current,
    required this.picker,
    required this.refresh,
    required this.showAlerts,
    required this.navigate,
    required this.body,
  });
  final RowData shop;
  final RowData? branch;
  final bool owner;
  final int alerts, current, unread;
  final List<BranchTab> pages;
  final VoidCallback picker, refresh, showAlerts;
  final ValueChanged<BranchTab> navigate;
  final Widget body;
  @override
  Widget build(BuildContext context) {
    final s = context.say;
    String title(BranchTab t) => switch (t) {
      BranchTab.home => s('الرئيسية', 'Home'),
      BranchTab.orders => s('الطلبات', 'Orders'),
      BranchTab.products => s('المنتجات', 'Products'),
      BranchTab.inbox => s('الرسائل', 'Messages'),
      BranchTab.store => s('متجري', 'Store'),
    };
    IconData icon(BranchTab t) => switch (t) {
      BranchTab.home => Seen.home,
      BranchTab.orders => Icons.assignment_outlined,
      BranchTab.products => Icons.inventory_2_outlined,
      BranchTab.inbox => Seen.chat,
      BranchTab.store => Seen.shop,
    };

    final bar = AppBar(
      automaticallyImplyLeading: pages.length == 1,
      titleSpacing: 16,
      title: Row(
        children: [
          if (shop['logo'] != null)
            ClipRRect(
              borderRadius: SeenRadius.small,
              child: Image.memory(
                pictureBytes(shop['logo']),
                cacheWidth: 110,
                width: 36,
                height: 36,
              ),
            )
          else
            const Icon(Seen.shop, size: 23),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              shop['name'],
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (branch != null)
            Flexible(
              child: TextButton(
                onPressed: picker,
                style: SeenStyle.button(
                  context,
                  SeenSurface.control,
                  classic: TextButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainer,
                    shape: const RoundedRectangleBorder(
                      borderRadius: SeenRadius.card,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        branch!['name'],
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, size: 19),
                  ],
                ),
              ),
            ),
        ],
      ),
      actions: [
        if (owner && branch != null)
          IconButton(
            tooltip: s('تنبيهات الفرع', 'Branch alerts'),
            onPressed: showAlerts,
            icon: Badge(
              isLabelVisible: alerts > 0,
              backgroundColor: Seen.gold,
              textColor: Seen.ink,
              label: Text('$alerts'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          )
        else
          IconButton(
            tooltip: s('تحديث', 'Refresh'),
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
          ),
      ],
    );
    // Neither the bottom bar nor the wide rail supports a single destination.
    if (pages.length == 1) {
      return Scaffold(appBar: bar, body: SafeArea(top: false, child: body));
    }
    return SeenShell(
      appBar: bar,
      selected: current,
      onSelect: (i) => navigate(pages[i]),
      destinations: [
        for (final item in pages)
          NavigationDestination(
            icon: Badge(
              isLabelVisible: item == BranchTab.inbox && unread > 0,
              backgroundColor: Seen.ink,
              textColor: Seen.gold,
              label: Text('$unread'),
              child: Icon(icon(item)),
            ),
            label: title(item),
          ),
      ],
      body: body,
    );
  }
}

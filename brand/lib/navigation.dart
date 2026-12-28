import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'tokens.dart';
import 'layout.dart';
import 'glass.dart';
import 'notch_bar.dart';
export 'notch_bar.dart';

extension SeenNavigate on BuildContext {
  /// False once another page, dialog or sheet covers this place, also when it
  /// lives in a tab with its own history and the cover is on the root.
  bool get seenOnTop {
    if (!mounted) return false;
    BuildContext place = this;
    while (true) {
      final route = ModalRoute.of(place);
      if (route == null) return true;
      if (!route.isCurrent) return false;
      final above = route.navigator?.context;
      if (above == null || !above.mounted) return true;
      place = above;
    }
  }

  /// Closes the page of this place, and only that one. After a wait the page
  /// may already be on its way out because the session or the branch changed,
  /// and a plain pop would then close whatever lies under it.
  void leave<T>([T? result]) {
    if (!mounted) return;
    final route = ModalRoute.of(this);
    if (route != null && route.isCurrent) Navigator.pop(this, result);
  }

  /// Opens [page] once. A second tap arrives when this place is already
  /// covered, so it opens nothing. No timers are involved.
  Future<T?> go<T>(Widget page, {bool root = false}) async {
    if (!seenOnTop) return null;
    FocusManager.instance.primaryFocus?.unfocus();
    return Navigator.of(
      this,
      rootNavigator: root,
    ).push<T>(MaterialPageRoute<T>(builder: (_) => page));
  }
}

/// One navigation frame for the three applications: a bottom bar on phones and
/// a side rail when the window is wide or short.
class SeenShell extends StatelessWidget {
  const SeenShell({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.destinations,
    required this.body,
    this.appBar,
  });
  final int selected;
  final ValueChanged<int>? onSelect;
  final List<NavigationDestination> destinations;
  final Widget body;
  final PreferredSizeWidget? appBar;
  @override
  Widget build(BuildContext context) {
    final window = SeenWindow.of(context);
    final showBottom =
        !window.rail && MediaQuery.viewInsetsOf(context).bottom == 0;
    final bar = SafeArea(
      top: false,
      minimum: window.rail
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 8)
          : EdgeInsets.fromLTRB(
              window.tight ? 4 : 12,
              0,
              window.tight ? 4 : 12,
              10,
            ),
      child: SeenNotchBar(
        key: ValueKey(window.rail ? 'seen-rail' : 'seen-bar'),
        vertical: window.rail,
        selected: selected,
        onSelect: onSelect,
        items: destinations,
      ),
    );
    return Scaffold(
      // The backdrop stays below both layers. Keep page shadows and scroll
      // effects inside the content viewport, away from the navigation.
      backgroundColor: SeenStyle.glass(context) ? Colors.transparent : null,
      appBar: appBar,
      body: Row(
        children: [
          if (window.rail) bar,
          Expanded(child: ClipRect(child: body)),
        ],
      ),
      bottomNavigationBar: showBottom ? RepaintBoundary(child: bar) : null,
    );
  }
}

/// A second tap on the active tab returns to the start, preserving its filters.
bool seenScrollHome(BuildContext context, ScrollController? controller) {
  if (controller == null || controller.positions.length != 1) return false;
  final p = controller.position;
  if (!p.hasContentDimensions || p.pixels <= p.minScrollExtent + 1)
    return false;
  if (SeenMotion.reduced(context)) {
    controller.jumpTo(p.minScrollExtent);
  } else {
    controller.animateTo(
      p.minScrollExtent,
      duration: SeenMotion.scrollHome,
      curve: SeenMotion.enter,
    );
  }
  return true;
}

/// Tabs keep their state. Only the visible one runs animations.
class SeenTabs extends StatelessWidget {
  const SeenTabs({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SeenEntrance(
    token: index,
    child: IndexedStack(
      index: index,
      children: [
        for (int i = 0; i < children.length; i++)
          TickerMode(enabled: i == index, child: children[i]),
      ],
    ),
  );
}

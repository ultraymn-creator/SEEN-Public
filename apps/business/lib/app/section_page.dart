part of '../main.dart';

/// The frame of a list: inside a tab, or a page of its own with [title].
class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    this.title,
    this.actions = const [],
    this.scroll,
    required this.onRefresh,
    required this.children,
  });
  final String? title;
  final List<Widget> actions;
  final ScrollController? scroll;
  final Future<void> Function() onRefresh;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      child: SeenBody(
        child: SeenRefresh(
          onRefresh: onRefresh,
          child: ListView(
            controller: scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              SeenSpace.l,
              12,
              SeenSpace.l,
              40 + SeenStyle.under(context),
            ),
            children: children,
          ),
        ),
      ),
    );
    final name = title;
    if (name == null)
      return Material(
        // The page itself shows behind glass.
        type: SeenStyle.glass(context)
            ? MaterialType.transparency
            : MaterialType.canvas,
        child: body,
      );
    return Scaffold(
      appBar: AppBar(title: Text(name), actions: actions),
      body: body,
    );
  }
}

/// Why nothing can be shown, and a way to try again.
class FailedRead extends StatelessWidget {
  const FailedRead(this.error, this.retry, {super.key});
  final Object error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error is int) Text(context.error(error), textAlign: TextAlign.center),
      SeenNotice.failed(error, retry: retry),
    ],
  );
}

class RefreshButton extends StatelessWidget {
  const RefreshButton(this.onPressed, {super.key});
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.say('تحديث', 'Refresh'),
    onPressed: onPressed,
    icon: const Icon(Icons.refresh),
  );
}

/// The rows under the tools of a list, in every state it can be in.
List<Widget> sectionRows<T>(
  BuildContext context,
  ListController<T> source, {
  Iterable<T>? items,
  required String empty,
  required Widget Function(T row) row,
  bool more = true,
}) {
  final list = source.list, error = list.error;
  if (source.failed) return [FailedRead(error!, source.load)];
  if (source.asking || list.waiting) return const [SeenLoading()];
  final shown = items ?? list.items;
  return [
    if (error != null) SeenStale(error, retry: source.load),
    if (shown.isEmpty) SeenNotice(SeenStatus.empty, emptyLabel: empty),
    for (final item in shown) row(item),
    if (more && list.next != null)
      OutlinedButton(
        onPressed: list.busy ? null : source.more,
        child: Text(
          list.growing
              ? context.say('جارٍ التحميل…', 'Loading…')
              : context.say('عرض المزيد', 'Load more'),
        ),
      ),
  ];
}

/// The text of the search field, cleared when the controller clears it.
mixin SearchText<W extends StatefulWidget> on State<W> {
  ListController<Object?> get source;
  final search = TextEditingController();
  int _clears = 0;

  @override
  void initState() {
    super.initState();
    _clears = source.clears;
    search.text = source.query;
    source.addListener(_follow);
  }

  void _follow() {
    if (_clears == source.clears) return;
    _clears = source.clears;
    search.clear();
  }

  @override
  void dispose() {
    source.removeListener(_follow);
    search.dispose();
    super.dispose();
  }
}

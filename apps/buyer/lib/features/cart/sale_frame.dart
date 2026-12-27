import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/issues.dart';

/// The layout of the cart, review and order screens in every state.
///
/// A failed refresh keeps what is on screen and says so above it.
class SaleFrame extends StatelessWidget {
  const SaleFrame({
    super.key,
    required this.onRefresh,
    required this.error,
    required this.children,
    this.bar,
    this.scroll,
  });
  final Future<void> Function() onRefresh;
  final Object? error;

  /// Null while there is nothing to show.
  final List<Widget>? children;
  final Widget? bar;
  final ScrollController? scroll;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), rows = children, failure = error;
    return Column(
      children: [
        Expanded(
          child: SeenBody(
            child: SeenRefresh(
              onRefresh: onRefresh,
              child: ListView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  32 +
                      (bar != null && rows != null
                          ? 0
                          : SeenStyle.under(context)),
                ),
                children: rows != null
                    ? [
                        if (failure != null)
                          SeenStale(failure, retry: onRefresh),
                        ...rows,
                      ]
                    : failure == null
                    ? const [SeenLoading()]
                    : [
                        Text(
                          saleFailure(context, failure),
                          textAlign: TextAlign.center,
                        ),
                        SeenNotice.failed(failure, retry: onRefresh),
                      ],
              ),
            ),
          ),
        ),
        if (bar != null && rows != null)
          SeenActionBar(
            classic: BoxDecoration(
              color: t.colorScheme.surface,
              border: Border(
                top: BorderSide(color: t.colorScheme.outlineVariant),
              ),
            ),
            child: SeenBody(
              shrink: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: bar,
              ),
            ),
          ),
      ],
    );
  }
}

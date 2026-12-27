import 'package:material_ui/material_ui.dart';

import 'navigation.dart';
import 'glass.dart';
import 'glass_surface.dart';
import 'tokens.dart';

/// Replaces the previous message instead of queueing behind it.
void seenToast(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action));
}

/// The one confirmation used before an action. Dismissing it means no.
Future<bool> seenConfirm(
  BuildContext context,
  String title, {
  String? body,
  Widget? content,
  String? yes,
  String? no,
}) async {
  if (!context.seenOnTop) return false;
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(title),
          content: body == null && content == null
              ? null
              : SingleChildScrollView(child: content ?? Text(body!)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(no ?? (ar ? 'رجوع' : 'Back')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(yes ?? (ar ? 'تأكيد' : 'Confirm')),
            ),
          ],
        ),
      ) ??
      false;
}

/// A bottom sheet that follows the keyboard and stays readable on tablets.
Future<T?> seenSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool dismissible = true,
}) async {
  if (!context.seenOnTop) return null;
  FocusManager.instance.primaryFocus?.unfocus();
  final glass = SeenStyle.glass(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: glass ? Colors.transparent : null,
    shape: glass ? const RoundedRectangleBorder() : null,
    showDragHandle: dismissible && !glass,
    isDismissible: dismissible,
    enableDrag: dismissible,
    constraints: const BoxConstraints(maxWidth: SeenSize.sheet),
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: glass ? _Pane(dismissible, builder(sheet)) : builder(sheet),
    ),
  );
}

/// The glass of a sheet. The page stays visible through it, so it carries its
/// own handle and ends above whatever covers the bottom of the page.
class _Pane extends StatelessWidget {
  const _Pane(this.dismissible, this.child);
  final bool dismissible;
  final Widget child;
  @override
  Widget build(BuildContext context) => SeenGlass(
    kind: SeenSurface.sheet,
    radius: SeenCurve.sheet,
    below: SeenCurve.sheet,
    child: Material(
      type: MaterialType.transparency,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dismissible)
              Semantics(
                button: true,
                label: MaterialLocalizations.of(
                  context,
                ).modalBarrierDismissLabel,
                onTap: () => Navigator.maybePop(context),
                child: SizedBox(
                  height: 30,
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: ShapeDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: .28),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                ),
              ),
            Flexible(child: child),
          ],
        ),
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';

import 'glass.dart';
import 'glass_surface.dart';
import 'tokens.dart';

Widget seenButtonFeedback(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) {
  if (MediaQuery.disableAnimationsOf(context))
    return child ?? const SizedBox.shrink();
  final down =
      states.contains(WidgetState.pressed) &&
      !states.contains(WidgetState.disabled);
  return AnimatedScale(
    scale: down ? 0.965 : 1,
    curve: SeenMotion.enter,
    duration: down ? SeenMotion.buttonIn : SeenMotion.image,
    child: child,
  );
}

/// Observe touch without competing with scrolling, InkWell or screen readers.
class SeenPress extends StatefulWidget {
  const SeenPress({super.key, required this.child});
  final Widget child;
  @override
  State<SeenPress> createState() => _SeenPressState();
}

class _SeenPressState extends State<SeenPress> {
  int? pointer;
  Offset start = Offset.zero;
  void clear(PointerEvent e) {
    if (e.pointer == pointer) setState(() => pointer = null);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (e) {
        if (!reduce && pointer == null && e.buttons == 1) {
          start = e.position;
          setState(() => pointer = e.pointer);
        }
      },
      onPointerMove: (e) {
        if ((e.position - start).distance > 8) clear(e);
      },
      onPointerUp: clear,
      onPointerCancel: clear,
      child: AnimatedScale(
        duration: reduce
            ? Duration.zero
            : pointer == null
            ? SeenMotion.pressOut
            : SeenMotion.pressIn,
        scale: pointer == null || reduce ? 1 : .985,
        curve: SeenMotion.enter,
        child: widget.child,
      ),
    );
  }
}

/// Keep Flutter's native drag threshold, cancellation and nested scroll handling.
class SeenRefresh extends StatefulWidget {
  const SeenRefresh({super.key, required this.child, required this.onRefresh});
  final Widget child;
  final Future<void> Function() onRefresh;
  @override
  State<SeenRefresh> createState() => _SeenRefreshState();
}

class _SeenRefreshState extends State<SeenRefresh> {
  RefreshIndicatorStatus? status;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final duration = SeenMotion.of(context, SeenMotion.quick);
    final armed = status == RefreshIndicatorStatus.armed;
    final reading =
        status == RefreshIndicatorStatus.refresh ||
        status == RefreshIndicatorStatus.snap;
    final visible = armed || reading || status == RefreshIndicatorStatus.drag;
    final label = reading || status == RefreshIndicatorStatus.done
        ? (ar ? 'جارٍ التحديث' : 'Refreshing')
        : armed
        ? (ar ? 'أفلت للتحديث' : 'Release to refresh')
        : (ar ? 'اسحب للتحديث' : 'Pull to refresh');
    return Stack(
      fit: StackFit.passthrough,
      children: [
        RefreshIndicator.noSpinner(
          onRefresh: widget.onRefresh,
          onStatusChange: (next) {
            if (mounted && next != status) setState(() => status = next);
          },
          child: widget.child,
        ),
        if (visible || (duration != Duration.zero && status != null))
          Positioned(
            top: 8,
            left: 12,
            right: 12,
            child: IgnorePointer(
              child: ExcludeSemantics(
                excluding: !visible,
                child: AnimatedSlide(
                  duration: duration,
                  curve: SeenMotion.enter,
                  offset: visible ? Offset.zero : const Offset(0, -.35),
                  child: AnimatedOpacity(
                    opacity: visible ? 1 : 0,
                    onEnd: () {
                      if (mounted &&
                          (status == RefreshIndicatorStatus.canceled ||
                              status == RefreshIndicatorStatus.done))
                        setState(() => status = null);
                    },
                    duration: duration,
                    child: Center(
                      child: SeenPlate(
                        kind: SeenSurface.toast,
                        corners: null,
                        elevation: 2,
                        color: Theme.of(context).colorScheme.inverseSurface,
                        shape: const StadiumBorder(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedRotation(
                                turns: armed || reading ? 0.5 : 0,
                                duration: duration,
                                child: Icon(
                                  reading
                                      ? Icons.sync
                                      : Icons.arrow_downward_rounded,
                                  size: 17,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onInverseSurface,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    label,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onInverseSurface,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

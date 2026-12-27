import 'dart:async';

import 'package:animations/animations.dart';

import 'package:material_ui/material_ui.dart';

import 'glass.dart';
import 'glass_page.dart';
import 'glass_surface.dart';
import 'tokens.dart';

/// Retain the native Android back dispatcher, including interactive cancellation.
class SeenAndroidTransition extends PredictiveBackPageTransitionsBuilder {
  const SeenAndroidTransition();
  @override
  Duration get transitionDuration => SeenMotion.page;
  @override
  Duration get reverseTransitionDuration => SeenMotion.pageBack;
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return super.buildTransitions(
      route,
      context,
      reduce ? kAlwaysCompleteAnimation : animation,
      reduce ? kAlwaysDismissedAnimation : secondaryAnimation,
      SeenPagePaper(
        arriving: animation,
        leaving: secondaryAnimation,
        child: child,
      ),
    );
  }
}

/// Animate only the incoming surface. Never retain a screenshot of a previous scope.
class SeenEntrance extends StatefulWidget {
  const SeenEntrance({
    super.key,
    required this.token,
    this.directional = false,
    required this.child,
  });
  final Object token;
  final bool directional;
  final Widget child;
  @override
  State<SeenEntrance> createState() => _SeenEntranceState();
}

class _SeenEntranceState extends State<SeenEntrance>
    with SingleTickerProviderStateMixin {
  bool back = false;
  late final controller = AnimationController(
    vsync: this,
    duration: SeenMotion.tab,
    value: 1,
  );
  @override
  void didUpdateWidget(SeenEntrance old) {
    super.didUpdateWidget(old);
    if (old.token != widget.token) {
      back = widget.directional && (widget.token as int) < (old.token as int);
      controller.duration = widget.directional
          ? SeenMotion.step
          : SeenMotion.tab;
      if (MediaQuery.disableAnimationsOf(context)) {
        controller.value = 1;
      } else {
        controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final Animation<double> value = reduced
        ? kAlwaysCompleteAnimation
        : controller;
    if (widget.directional) {
      final left = (Directionality.of(context) == TextDirection.rtl) != back;
      return SharedAxisTransition(
        animation: left ? kAlwaysCompleteAnimation : value,
        secondaryAnimation: left
            ? ReverseAnimation(value)
            : kAlwaysDismissedAnimation,
        transitionType: SharedAxisTransitionType.horizontal,
        fillColor: Colors.transparent,
        child: widget.child,
      );
    }
    return FadeThroughTransition(
      animation: value,
      secondaryAnimation: kAlwaysDismissedAnimation,
      fillColor: Colors.transparent,
      child: widget.child,
    );
  }
}

/// Static shapes only on a cold read. No synthetic data and no repeating animation.
class SeenLoading extends StatefulWidget {
  const SeenLoading({super.key, this.compact = false});
  final bool compact;
  @override
  State<SeenLoading> createState() => _SeenLoadingState();
}

class _SeenLoadingState extends State<SeenLoading> {
  Timer? reveal, slow;
  bool visible = false, long = false;
  @override
  void initState() {
    super.initState();
    reveal = Timer(
      SeenMotion.loadingReveal,
      () => setState(() => visible = true),
    );
    slow = Timer(SeenMotion.loadingSlow, () => setState(() => long = true));
  }

  @override
  void dispose() {
    reveal?.cancel();
    slow?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final theme = Theme.of(context);
    final label = long
        ? (ar ? 'الاتصال يستغرق وقتًا أطول' : 'Taking longer than usual')
        : (ar ? 'جارٍ التحميل' : 'Loading');
    if (!visible) return const SizedBox.shrink();
    Widget block(double height) => Container(
      height: height,
      decoration: SeenStyle.box(
        context,
        SeenSurface.control,
        corners: height > 20 ? SeenCurve.row : null,
        classic: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(alpha: .075),
          borderRadius: SeenRadius.small,
        ),
      ),
    );
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!widget.compact)
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          SizedBox(width: 48, child: block(48)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FractionallySizedBox(
                                  widthFactor: .78,
                                  child: block(13),
                                ),
                                const SizedBox(height: 10),
                                FractionallySizedBox(
                                  widthFactor: .45,
                                  child: block(10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                if (widget.compact || long)
                  Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget seenImageFrame(
  BuildContext context,
  Widget image,
  int? frame,
  bool sync,
) {
  if (sync || MediaQuery.disableAnimationsOf(context)) return image;
  return AnimatedOpacity(
    opacity: frame == null ? 0 : 1,
    duration: SeenMotion.image,
    child: image,
  );
}

/// Show the route immediately, then populate it once its scoped read completes.
class SeenReadPage extends StatefulWidget {
  const SeenReadPage({super.key, required this.title, required this.read});
  final String title;
  final Future<Widget> Function() read;
  @override
  State<SeenReadPage> createState() => _SeenReadPageState();
}

class _SeenReadPageState extends State<SeenReadPage> {
  late Future<Widget> request = widget.read();
  @override
  Widget build(BuildContext context) => FutureBuilder<Widget>(
    future: request,
    builder: (context, result) {
      if (result.hasData) return result.requireData;
      final ar = Localizations.localeOf(context).languageCode == 'ar';
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: SafeArea(
          child: Center(
            child: result.hasError
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ar ? 'تعذّر فتح التفاصيل' : 'Details unavailable'),
                      OutlinedButton(
                        onPressed: () =>
                            setState(() => request = widget.read()),
                        child: Text(ar ? 'إعادة المحاولة' : 'Try again'),
                      ),
                    ],
                  )
                : const SeenLoading(),
          ),
        ),
      );
    },
  );
}

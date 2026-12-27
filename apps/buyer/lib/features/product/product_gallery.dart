import 'dart:async';

import 'package:seen_design/seen_design.dart';
import 'package:seen_buyer/features/catalog/product_card.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:material_ui/material_ui.dart';

/// Carries a photo between its card and the product page.
class ProductFlight extends StatelessWidget {
  const ProductFlight(this.tag, {super.key, required this.child});
  final Object? tag;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      tag == null || SeenMotion.reduced(context)
      ? child
      : Hero(tag: tag!, transitionOnUserGestures: true, child: child);
}

/// Swiping or zooming a photo rebuilds the gallery only, not the page.
class ProductGallery extends StatefulWidget {
  const ProductGallery(this.images, {super.key, this.preview, this.flight});
  final List<Uri> images;
  final Uri? preview;
  final Object? flight;
  static double heightOf(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * .4).clamp(220.0, 420.0);
  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int picture = 0;
  Uri? warmed;
  bool zoomed = false;

  /// Reads only the next photo, once the customer starts swiping.
  void warmNext(List<Uri> images, int index, int pixels) {
    if (index >= images.length ||
        images[index] == warmed ||
        ModalRoute.of(context)?.isCurrent != true ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed)
      return;
    warmed = images[index];
    unawaited(
      precacheImage(productImage(warmed!, pixels), context, onError: (_, _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final height = ProductGallery.heightOf(context);
    final pixels =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(640, 1300);
    if (images.isEmpty)
      return SizedBox(height: height * .6, child: const PhotoPlaceholder());
    return Column(
      children: [
        SizedBox(
          height: height,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              if (n.depth == 0 &&
                  n.dragDetails != null &&
                  n.metrics.axis == Axis.horizontal)
                warmNext(images, picture + 1, pixels);
              return false;
            },
            child: PageView.builder(
              key: ValueKey(images.join('|')),
              physics: zoomed ? const NeverScrollableScrollPhysics() : null,
              itemCount: images.length,
              onPageChanged: (i) => setState(() {
                picture = i;
                zoomed = false;
              }),
              itemBuilder: (c, i) {
                final uri = images[i];
                Widget image = photo(
                  c,
                  uri,
                  width: pixels,
                  thumbnail: uri == widget.preview && pixels != 640,
                );
                if (i == 0 && !zoomed && uri == widget.preview)
                  image = ProductFlight(widget.flight, child: image);
                return ZoomPhoto(
                  key: ValueKey((uri, i)),
                  changed: (value) {
                    if (mounted && picture == i && zoomed != value)
                      setState(() => zoomed = value);
                  },
                  child: image,
                );
              },
            ),
          ),
        ),
        if (images.length > 1)
          Semantics(
            label: context.say(
              'الصورة ${picture + 1} من ${images.length}',
              'Image ${picture + 1} of ${images.length}',
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < images.length; i++)
                    AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 175),
                      curve: Curves.easeOutCubic,
                      width: i == picture ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: SeenStyle.box(
                        context,
                        i == picture
                            ? SeenSurface.primary
                            : SeenSurface.control,
                        corners: null,
                        classic: BoxDecoration(
                          color: i == picture
                              ? Seen.gold
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class ZoomPhoto extends StatefulWidget {
  const ZoomPhoto({super.key, required this.child, required this.changed});
  final Widget child;
  final ValueChanged<bool> changed;
  @override
  State<ZoomPhoto> createState() => ZoomPhotoState();
}

class ZoomPhotoState extends State<ZoomPhoto>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => zoomed;
  final transform = TransformationController();
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 215),
  )..addListener(tick);
  Matrix4Tween? tween;
  Offset focal = Offset.zero;
  bool zoomed = false;
  void tick() {
    final t = tween;
    if (t != null)
      transform.value = t.transform(
        Curves.easeOutCubic.transform(motion.value),
      );
  }

  void sync() {
    final value = transform.value.getMaxScaleOnAxis() > 1.001;
    if (value != zoomed) {
      setState(() => zoomed = value);
      updateKeepAlive();
      widget.changed(value);
    }
  }

  @override
  void initState() {
    super.initState();
    transform.addListener(sync);
  }

  @override
  void dispose() {
    if (zoomed) {
      final reset = widget.changed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        reset(false);
      });
    }
    motion.dispose();
    transform.dispose();
    super.dispose();
  }

  void toggle() {
    motion.stop();
    final target = Matrix4.identity();
    if (!zoomed) {
      target.setEntry(0, 0, 2.5);
      target.setEntry(1, 1, 2.5);
      target.setEntry(0, 3, -1.5 * focal.dx);
      target.setEntry(1, 3, -1.5 * focal.dy);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      transform.value = target;
      return;
    }
    tween = Matrix4Tween(begin: transform.value.clone(), end: target);
    motion.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return GestureDetector(
      onDoubleTapDown: (d) => focal = d.localPosition,
      onDoubleTap: toggle,
      child: InteractiveViewer(
        transformationController: transform,
        maxScale: 4,
        panEnabled: zoomed,
        onInteractionStart: (_) => motion.stop(),
        child: SizedBox.expand(child: widget.child),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/discovery_api.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/catalog/heart.dart';
import 'package:seen_buyer/features/product/product_page.dart';

ImageProvider productImage(Uri uri, int pixels) => ResizeImage(
  NetworkImage(uri.toString()),
  width: pixels,
  height: pixels,
  policy: ResizeImagePolicy.fit,
);
Widget photo(
  BuildContext c,
  Uri uri, {
  int width = 640,
  bool thumbnail = false,
}) => Image(
  image: productImage(uri, width),
  fit: BoxFit.contain,
  frameBuilder: (context, child, frame, sync) {
    if (thumbnail && frame == null) return photo(context, uri);
    return seenImageFrame(context, child, frame, sync);
  },
  semanticLabel: c.say('صورة المنتج', 'Product image'),
  errorBuilder: (_, _, _) =>
      thumbnail ? photo(c, uri) : const PhotoPlaceholder(),
);

class PhotoPlaceholder extends StatelessWidget {
  const PhotoPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: SeenStyle.box(
      context,
      SeenSurface.field,
      classic: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
      ),
    ),
    child: Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 30,
        color: Theme.of(context).colorScheme.outline,
        semanticLabel: context.say('لا توجد صورة', 'No image'),
      ),
    ),
  );
}

class ProductTile extends StatefulWidget {
  const ProductTile(this.o, {super.key});
  final Offer o;
  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  final identity = Object();
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final o = widget.o;
    final tag = (identity, o.id, o.image);
    final animate = o.image != null && !MediaQuery.disableAnimationsOf(context);
    final glass = SeenStyle.glass(context);
    return SeenPress(
      child: SeenPlate(
        // The light of the pane stays behind the photo.
        onTop: false,
        color: t.colorScheme.surface,
        clip: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: Seen.radius,
          side: BorderSide(color: t.colorScheme.outlineVariant),
        ),
        child: InkWell(
          onTap: () {
            if (ModalRoute.of(context)?.isCurrent == true)
              context.open(
                ProductPage(
                  o.id,
                  preview: o.image,
                  flight: animate ? tag : null,
                ),
              );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: AlignmentDirectional.topEnd,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: EdgeInsets.all(glass ? 6 : 0),
                      child: ClipRRect(
                        borderRadius: SeenCurve.row,
                        clipBehavior: glass ? Clip.antiAlias : Clip.none,
                        child: o.image == null
                            ? const PhotoPlaceholder()
                            : animate
                            ? Hero(
                                tag: tag,
                                transitionOnUserGestures: true,
                                child: photo(context, o.image!),
                              )
                            : photo(context, o.image!),
                      ),
                    ),
                  ),
                  Padding(padding: const EdgeInsets.all(4), child: Heart(o.id)),
                  if (!o.available)
                    PositionedDirectional(
                      bottom: 8,
                      start: 8,
                      child: SeenTag(context.say('غير متوفر', 'Unavailable')),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o.name,
                      style: t.textTheme.bodyLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.money(o.price, o.currency),
                      style: t.textTheme.titleLarge,
                    ),
                    Text(
                      context.say('لكل ${o.unit}', 'per ${o.unit}'),
                      style: t.textTheme.bodySmall,
                    ),
                    if (o.bulk case final bulk?)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: SeenTag(
                          context.say(
                            'جملة من ${bulk.minimum}: ${context.money(bulk.price, o.currency)}',
                            'From ${bulk.minimum}: ${context.money(bulk.price, o.currency)}',
                          ),
                          strong: true,
                        ),
                      ),
                    if (o.minimum > 1)
                      Text(
                        context.say(
                          'أقل طلب ${o.minimum} ${o.unit}',
                          'Minimum ${o.minimum} ${o.unit}',
                        ),
                        style: t.textTheme.bodySmall,
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Seen.shop,
                          size: 15,
                          color: t.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            o.seller,
                            style: t.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Equal-height rows. One column when the text is enlarged on a small phone.
class OfferGrid extends StatelessWidget {
  const OfferGrid(this.items, {super.key, this.footer});
  static const double cell = 140;
  final List<Offer> items;
  final Widget Function(Offer)? footer;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final count = SeenWindow.columns(
        context,
        bounds.maxWidth,
        minimum: OfferGrid.cell,
        gap: SeenSpace.s,
      );
      return Column(
        children: [
          for (var i = 0; i < items.length; i += count)
            Padding(
              padding: const EdgeInsets.only(top: SeenSpace.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = i; j < i + count; j++) ...[
                    if (j > i) const SizedBox(width: SeenSpace.s),
                    Expanded(
                      child: j >= items.length
                          ? const SizedBox.shrink()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ProductTile(items[j]),
                                if (footer != null) footer!(items[j]),
                              ],
                            ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// A compact row for related offers, carts and the comparison list.
class OfferRow extends StatelessWidget {
  const OfferRow(this.o, {super.key, this.trailing});
  final Offer o;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final glass = SeenStyle.glass(context);
    return SeenRow(
      child: InkWell(
        borderRadius: Seen.radius,
        onTap: () => context.open(ProductPage(o.id)),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 8,
            horizontal: glass ? 10 : 0,
          ),
          child: Row(
            children: [
              OfferThumb(o.image),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.name, style: t.bodyLarge),
                    Text(
                      '${context.money(o.price, o.currency)} / ${o.unit}',
                      style: t.titleMedium,
                    ),
                    Text(
                      [
                        o.seller,
                        if (o.branch.isNotEmpty) o.branch,
                        if (!o.available)
                          context.say('غير متوفر', 'Unavailable'),
                      ].join(' · '),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              trailing ?? const Icon(Icons.arrow_forward_ios, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class OfferThumb extends StatelessWidget {
  const OfferThumb(this.image, {super.key, this.size = SeenSize.thumb});
  final Uri? image;
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: SeenRadius.card,
    child: SizedBox.square(
      dimension: size,
      child: image == null
          ? const PhotoPlaceholder()
          : photo(context, image!, width: 220),
    ),
  );
}

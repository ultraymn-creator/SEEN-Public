import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/discovery_api.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/stores/store_page.dart';

/// Average of delivered-shipment ratings, exactly as the server returned it.
class StoreRating extends StatelessWidget {
  const StoreRating(this.rating, {super.key, this.color});
  final StoreScore rating;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.star_rounded, size: 18, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          context.say(
            '${ltr(rating.average)} من 5 · عدد التقييمات ${rating.count}',
            '${rating.average} of 5 · ${rating.count} ratings',
          ),
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: color),
        ),
      ),
    ],
  );
}

class ShopAvatar extends StatelessWidget {
  const ShopAvatar(this.shop, {this.size = 46, super.key});
  final Shop shop;
  final double size;
  @override
  Widget build(BuildContext context) {
    final name = shop.name.trim();
    final fallback = ColoredBox(
      color: Seen.ink,
      child: Center(
        child: Text(
          name.isEmpty ? '' : name.characters.first,
          style: TextStyle(
            color: Seen.gold,
            fontWeight: FontWeight.bold,
            fontSize: size * .42,
          ),
        ),
      ),
    );
    final logo = shop.logo;
    Widget child = fallback;
    if (logo != null && logo.isNotEmpty) {
      try {
        child = Image.memory(
          base64Decode(logo),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        );
      } on FormatException {
        child = fallback;
      }
    }
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2),
        decoration: SeenStyle.box(
          context,
          SeenSurface.ink,
          corners: null,
          frame: const BorderSide(color: Seen.gold),
          classic: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Seen.gold),
          ),
        ),
        child: ClipOval(child: child),
      ),
    );
  }
}

class StoreRow extends StatelessWidget {
  const StoreRow(this.row, {super.key});
  final Shop row;
  @override
  Widget build(BuildContext context) => Card.outlined(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      leading: ShopAvatar(row),
      title: Text(row.name),
      subtitle: row.description.isEmpty
          ? null
          : Text(row.description, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.arrow_forward_ios, size: 15),
      onTap: () => context.open(StorePage(row.id)),
    ),
  );
}

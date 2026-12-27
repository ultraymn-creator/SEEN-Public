part of '../../main.dart';

/// Up to four product photos. The first one is the cover.
class ProductPhotos extends StatelessWidget {
  const ProductPhotos(
    this.photos, {
    super.key,
    required this.onPick,
    required this.onChanged,
  });

  /// The list belongs to the form. It is reordered in place.
  final List<Object> photos;
  final ValueChanged<bool> onPick;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.say;
    return SeenPanel(
      gold: true,
      margin: const EdgeInsets.only(bottom: SeenSpace.l),
      children: [
        if (photos.isEmpty) ...[
          const Icon(Icons.add_photo_alternate_outlined, size: 28),
          const SizedBox(height: SeenSpace.s),
          Text(
            s('أضف صورة الغلاف', 'Add a cover photo'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            s(
              'حتى ٤ صور · الأولى هي الغلاف',
              'Up to 4 photos · First is the cover',
            ),
            textAlign: TextAlign.center,
          ),
        ] else ...[
          SizedBox(height: 152, child: ProductImage(photos.first)),
          const SizedBox(height: SeenSpace.s),
          SizedBox(
            height: 78,
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: false,
              itemCount: photos.length,
              onReorderItem: (from, to) {
                photos.insert(to, photos.removeAt(from));
                onChanged();
              },
              itemBuilder: (c, i) => ReorderableDelayedDragStartListener(
                key: ObjectKey(photos[i]),
                index: i,
                child: GestureDetector(
                  onTap: () {
                    photos.insert(0, photos.removeAt(i));
                    onChanged();
                  },
                  child: Container(
                    width: 68,
                    margin: const EdgeInsets.all(3),
                    clipBehavior: Clip.antiAlias,
                    padding: SeenStyle.glass(c)
                        ? const EdgeInsets.all(3)
                        : null,
                    decoration: SeenStyle.box(
                      c,
                      i == 0 ? SeenSurface.primary : SeenSurface.control,
                      corners: SeenRadius.card,
                      classic: BoxDecoration(
                        borderRadius: SeenRadius.card,
                        border: Border.all(
                          color: i == 0 ? Seen.gold : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: SeenStyle.glass(c)
                          ? const BorderRadius.all(Radius.circular(9))
                          : BorderRadius.zero,
                      child: ProductImage(
                        photos[i],
                        fit: BoxFit.cover,
                        width: 150,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            s(
              'اضغط لتعيين الغلاف أو اسحب مطوّلًا للترتيب.',
              'Tap for cover or hold and drag to reorder.',
            ),
          ),
          TextButton.icon(
            onPressed: () {
              photos.removeAt(0);
              onChanged();
            },
            style: SeenStyle.button(context, SeenSurface.danger),
            icon: const Icon(Icons.delete_outline),
            label: Text(s('إزالة صورة الغلاف', 'Remove cover')),
          ),
        ],
        if (photos.length < 4)
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(s('الكاميرا', 'Camera')),
                  onPressed: () => onPick(true),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(s('الصور', 'Photos')),
                  onPressed: () => onPick(false),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

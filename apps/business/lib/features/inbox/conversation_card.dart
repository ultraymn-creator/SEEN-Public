part of '../../main.dart';

class ConversationCard extends StatelessWidget {
  const ConversationCard(this.item, this.open, {super.key});
  final RowData item;
  final VoidCallback? open;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context);
    final topic = item['topic'], unread = item['unread'] as int;
    final number = s('محادثة ${item['id']}', 'Conversation ${item['id']}');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SeenPlate(
        kind: unread > 0 ? SeenSurface.chosen : SeenSurface.card,
        corners: SeenCurve.menu,
        color: unread > 0
            ? Seen.gold.withValues(alpha: .09)
            : t.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: SeenRadius.card,
          side: BorderSide(
            color: unread > 0 ? Seen.gold : t.colorScheme.outlineVariant,
          ),
        ),
        child: InkWell(
          borderRadius: SeenRadius.card,
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox.square(
                  dimension: 50,
                  child: topic == null
                      ? const Icon(Seen.chat)
                      : FittedBox(child: ProductThumb(topic['image'])),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              topic == null ? number : topic['title'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.textTheme.labelLarge,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            inboxTime(context, item['latest']),
                            style: t.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      if (topic != null)
                        Text(number, style: t.textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['from_shop'] == 1
                                  ? "${s('ردّكم', 'You')}: ${item['preview']}"
                                  : item['preview'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: t.textTheme.bodyMedium?.copyWith(
                                fontWeight: unread > 0 ? FontWeight.w600 : null,
                              ),
                            ),
                          ),
                          if (unread > 0) ...[
                            const SizedBox(width: 8),
                            Badge(
                              backgroundColor: Seen.gold,
                              textColor: Seen.ink,
                              label: Text(
                                '$unread',
                                semanticsLabel: s(
                                  '$unread غير مقروءة',
                                  '$unread unread',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

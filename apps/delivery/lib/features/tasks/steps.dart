part of '../../main.dart';

/// Accept, pick up, deliver. The current step is the highlighted one.
class Steps extends StatelessWidget {
  const Steps(this.stage, {super.key});
  final TaskStage stage;
  @override
  Widget build(BuildContext context) {
    final now = stage.step;
    final t = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, text) in [
          context.say('القبول', 'Accept'),
          context.say('الاستلام', 'Pickup'),
          context.say('التسليم', 'Deliver'),
        ].indexed)
          Expanded(
            child: Semantics(
              selected: i == now,
              child: Column(
                children: [
                  SeenDisc(
                    radius: 18,
                    kind: i == now ? SeenSurface.primary : SeenSurface.control,
                    color: i == now
                        ? Seen.gold
                        : t.colorScheme.surfaceContainerHighest,
                    ink: i == now ? Seen.ink : t.colorScheme.onSurface,
                    child: i < now
                        ? const Icon(Icons.check, size: 20)
                        : Text('${i + 1}'),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: i == now
                        ? t.textTheme.titleSmall
                        : t.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

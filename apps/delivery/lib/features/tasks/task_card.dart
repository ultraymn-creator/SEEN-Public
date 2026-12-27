part of '../../main.dart';

/// A task the courier can open.
class TaskCard extends StatelessWidget {
  const TaskCard(this.task, this.onOpen, {super.key});
  final CourierTask task;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context) {
    final s = context.say;
    return SeenPress(
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTap: onOpen,
        child: SeenPanel(
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SeenTag(
                      context.status(task.stage.name),
                      strong: task.stage != TaskStage.transit,
                    ),
                  ),
                ),
                Text(
                  ltr('#${task.id}'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: SeenSpace.s),
            InfoLine(
              Icons.storefront_outlined,
              '${task.seller} · ${task.branch}',
            ),
            InfoLine(Icons.flag_outlined, task.area),
            const SizedBox(height: SeenSpace.m),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
              onPressed: onOpen,
              child: Text(s('فتح المهمة', 'Open task')),
            ),
          ],
        ),
      ),
    );
  }
}

/// An action kept on the device until the server returns its receipt.
class PendingEvent extends StatelessWidget {
  const PendingEvent(
    this.item, {
    super.key,
    required this.refused,
    required this.onSync,
    required this.onReview,
  });
  final RowData item;

  /// The server answered and did not accept it. Dispatch has to decide.
  final bool refused;
  final VoidCallback? onSync, onReview;
  @override
  Widget build(BuildContext context) {
    final s = context.say;
    return SeenPanel(
      gold: true,
      title:
          "${s('شحنة', 'Shipment')} ${ltr('#${item['shipment']}')} · ${context.status(item['action'])}",
      children: [
        Text(
          !refused
              ? s(
                  'محفوظ على جهازك وبانتظار إيصال الخادم. لا تُعد التحصيل.',
                  'Saved on this device, awaiting a server receipt. Do not collect again.',
                )
              : s(
                  'لم يعتمد الخادم الإجراء. راجع الشركة ولا تُعد التحصيل.',
                  'Event rejected. Contact dispatch. Do not collect again.',
                ),
        ),
        InfoLine(Icons.tag, item['event_id'], copy: true, numeric: true),
        const SizedBox(height: SeenSpace.s),
        FilledButton(
          onPressed: onSync,
          child: Text(s('تحقق ومزامنة', 'Check and sync')),
        ),
        if (refused)
          TextButton(
            onPressed: onReview,
            child: Text(
              s('راجعت الحالة مع الشركة', 'Reconciled with dispatch'),
            ),
          ),
      ],
    );
  }
}

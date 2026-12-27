part of '../../main.dart';

/// Ready-made reasons. The last one needs the courier's own words.
List<String> failureCauses(BuildContext context) => [
  context.say('العميل لا يرد', 'Customer not answering'),
  context.say('العنوان غير صحيح', 'Wrong address'),
  context.say('العميل طلب موعدًا آخر', 'Customer asked for another time'),
  context.say('العميل رفض الاستلام', 'Customer refused the shipment'),
  context.say('سبب آخر', 'Another reason'),
];

String failureText(List<String> causes, int cause, String note) =>
    cause == causes.length - 1
    ? note
    : note.isEmpty
    ? causes[cause]
    : '${causes[cause]}: $note';

class TaskCheck extends StatelessWidget {
  const TaskCheck(
    this.text, {
    super.key,
    required this.value,
    required this.onChanged,
  });
  final String text;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => SeenRow(
    kind: value ? SeenSurface.chosen : SeenSurface.row,
    inside: const EdgeInsets.symmetric(horizontal: 8),
    child: CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(text, style: Theme.of(context).textTheme.titleMedium),
      value: value,
      onChanged: onChanged == null ? null : (v) => onChanged!(v == true),
    ),
  );
}

/// What the courier needs to read at this stage, and nothing to press.
class _Directions extends StatelessWidget {
  const _Directions(this.point, {required this.pickup});
  final String point;
  final bool pickup;
  @override
  Widget build(BuildContext context) {
    final s = context.say;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.directions_outlined),
        label: Text(
          pickup
              ? s('الاتجاهات إلى الفرع', 'Directions to branch')
              : s('الاتجاهات إلى العميل', 'Directions to customer'),
        ),
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(s('فتح خرائط Google؟', 'Open Google Maps?')),
              content: Text(
                s(
                  'ستُرسل إحداثيات الوجهة إلى خرائط Google وقد تبقى في سجلّها.',
                  'The destination coordinates will be shared with Google Maps and may remain in its history.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(s('إلغاء', 'Cancel')),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(s('فتح', 'Open')),
                ),
              ],
            ),
          );
          if (confirmed != true || !context.mounted) return;
          if (!await openDirections(point) && context.mounted)
            context.notice(
              context.say(
                'تعذر فتح الخرائط. راجع وصف العنوان.',
                'Maps unavailable. Check the directions.',
              ),
            );
        },
      ),
    );
  }
}

class TaskDetails extends StatelessWidget {
  const TaskDetails(this.task, {super.key});
  final CourierTask task;
  @override
  Widget build(BuildContext context) {
    final s = context.say, stage = task.stage, address = task.address;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stage != TaskStage.failed) ...[
          Steps(stage),
          const SizedBox(height: SeenSpace.l),
        ],
        Text(
          context.status(stage.name),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: SeenSpace.xs),
        Text(switch (stage) {
          TaskStage.assigned => s(
            'راجع الفرع والمنطقة ثم اقبل المهمة.',
            'Check the branch and area, then accept.',
          ),
          TaskStage.accepted => s(
            'توجّه إلى الفرع واستلم الشحنة.',
            'Go to the branch and collect the shipment.',
          ),
          TaskStage.transit => s(
            'أوقف المركبة قبل استخدام التطبيق.',
            'Stop the vehicle before using the app.',
          ),
          TaskStage.failed => s(
            'سلّم الشحنة للفرع. تختفي المهمة بعد أن يؤكد الفرع الاستلام.',
            'Hand it to the branch. The task closes once the branch confirms.',
          ),
        }),
        const SizedBox(height: SeenSpace.l),
        if (stage == TaskStage.transit)
          SeenPanel(
            title: s('عنوان العميل', 'Customer address'),
            children: [
              InfoLine(Icons.map_outlined, task.area),
              if (address.landmark case final landmark?)
                InfoLine(Icons.location_on_outlined, landmark, copy: true),
              if (address.details case final details?)
                InfoLine(Icons.notes, details),
              if (address.point case final point?)
                _Directions(point, pickup: false),
              for (final phone in task.phones)
                InfoLine(
                  Icons.phone_outlined,
                  phone,
                  copy: true,
                  numeric: true,
                ),
            ],
          ),
        SeenPanel(
          title: s('الفرع', 'Branch'),
          children: [
            InfoLine(
              Icons.storefront_outlined,
              '${task.seller} · ${task.branch}',
            ),
            if (task.pickup case final pickup?)
              InfoLine(Icons.location_on_outlined, pickup, copy: true),
            if (task.pickupLocation.point case final point?
                when stage == TaskStage.accepted || stage == TaskStage.failed)
              _Directions(point, pickup: true),
            if (stage == TaskStage.assigned || stage == TaskStage.accepted)
              InfoLine(
                Icons.flag_outlined,
                "${s('التوصيل إلى', 'Deliver to')} ${task.area}",
              ),
            if (task.payMode == 'salary')
              InfoLine(
                Icons.payments_outlined,
                s('ضمن راتبك الشهري', 'Covered by your monthly salary'),
              )
            else if (task.driverDue case final due?)
              InfoLine(
                Icons.payments_outlined,
                "${s('أجرك بعد التسليم', 'Your fee on delivery')} ${context.money(due)}",
              ),
          ],
        ),
        if (task.items.isNotEmpty)
          SeenPanel(
            title: s('محتويات الشحنة', 'Shipment contents'),
            children: [
              for (final line in task.items)
                SeenAmount(line.title, '${ltr(line.quantity)} ${line.unit}'),
            ],
          ),
      ],
    );
  }
}

/// Why the shipment could not be delivered.
class FailureForm extends StatelessWidget {
  const FailureForm(this.work, this.reason, {super.key});
  final TaskController work;
  final TextEditingController reason;
  @override
  Widget build(BuildContext context) {
    final s = context.say, causes = failureCauses(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeenPanel(
          title: s('لماذا تعذّر التسليم؟', 'Why did delivery fail?'),
          children: [
            for (final (i, text) in causes.indexed)
              SeenRow(
                kind: work.cause == i ? SeenSurface.chosen : SeenSurface.row,
                inside: const EdgeInsets.symmetric(horizontal: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    work.cause == i
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(text),
                  selected: work.cause == i,
                  onTap: work.busy ? null : () => work.choose(i),
                ),
              ),
            const SizedBox(height: SeenSpace.s),
            TextField(
              controller: reason,
              minLines: 1,
              maxLines: 4,
              maxLength: 400,
              decoration: InputDecoration(
                labelText: work.cause == causes.length - 1
                    ? s('اكتب السبب', 'Write the reason')
                    : s('ملاحظة (اختياري)', 'Note (optional)'),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: work.busy ? null : () => work.fail(false),
          child: Text(s('رجوع إلى التسليم', 'Back to delivery')),
        ),
      ],
    );
  }
}

/// The money and the proof.
class HandoverForm extends StatelessWidget {
  const HandoverForm(this.task, this.work, this.onPick, {super.key});
  final CourierTask task;
  final TaskController work;
  final VoidCallback onPick;
  @override
  Widget build(BuildContext context) {
    final s = context.say;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeenPanel(
          gold: true,
          title: task.prepaid
              ? s('لا تقبض أي مبلغ', 'Collect nothing')
              : s('اقبض نقدًا', 'Collect in cash'),
          children: [
            if (task.prepaid)
              Text(s('الشحنة مدفوعة مسبقًا.', 'This shipment is already paid.'))
            else ...[
              Text(
                context.money(task.cash!),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: SeenSpace.xs),
              Text(
                s(
                  'إن لم يدفع العميل المبلغ كاملًا فلا تسلّم الشحنة، وتواصل مع الشركة.',
                  'If the customer cannot pay in full, keep the shipment and contact SEEN.',
                ),
              ),
            ],
            TaskCheck(
              task.prepaid
                  ? s('سلّمت الشحنة للعميل', 'I handed over the shipment')
                  : s('قبضت المبلغ كاملًا', 'I received the full amount'),
              value: work.checked,
              onChanged: work.busy ? null : work.check,
            ),
          ],
        ),
        SeenPanel(
          title: s('إثبات التسليم', 'Delivery proof'),
          children: [
            Text(
              s(
                'صوّر الشحنة عند مكان التسليم. تجنّب الأشخاص والوثائق. الحد 2 ميغابايت.',
                'Photograph the shipment at the door. Avoid people and documents. Limit 2 MB.',
              ),
            ),
            const SizedBox(height: SeenSpace.m),
            if (work.proof case final proof?)
              Padding(
                padding: const EdgeInsets.only(bottom: SeenSpace.m),
                child: Image.memory(
                  proof,
                  height: 160,
                  cacheWidth: 480,
                  errorBuilder: (_, _, _) =>
                      Text(s('تعذّر عرض الصورة', 'Cannot preview image')),
                ),
              ),
            OutlinedButton.icon(
              onPressed: work.busy ? null : onPick,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                work.proof == null
                    ? s('إرفاق صورة', 'Attach a photo')
                    : s('تغيير الصورة', 'Replace photo'),
              ),
            ),
          ],
        ),
        TextButton(
          style: SeenStyle.button(context, SeenSurface.danger),
          onPressed: work.busy ? null : () => work.fail(true),
          child: Text(s('تعذّر التسليم', 'Unable to deliver')),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/data/sale_models.dart';

extension OrderWords on BuildContext {
  String orderState(String value) => switch (value) {
    'confirmed' => say('تم تأكيد الطلب', 'Order confirmed'),
    'preparing' => say('يجهّزها المتجر', 'Being prepared'),
    'ready' => say('جاهزة للاستلام من الفرع', 'Ready for courier'),
    'assigned' => say('بانتظار قبول المندوب', 'Awaiting courier acceptance'),
    'accepted' => say('قبِل المندوب المهمة', 'Courier accepted'),
    'transit' => say('في الطريق إليك', 'On the way to you'),
    'failed' => say('تعذّر التسليم', 'Delivery failed'),
    'cancelled' => say('ملغاة', 'Cancelled'),
    'delivered' => say('تم التسليم', 'Delivered'),
    'paid' => say('مدفوعة', 'Paid'),
    'pending' => say('الدفع عند التسليم', 'Pay on delivery'),
    'open' => say('قيد المراجعة', 'Under review'),
    'allowed' => say('مقبول، بانتظار الاستلام', 'Approved, awaiting pickup'),
    'received' => say('استُلم المرتجع', 'Return received'),
    'refunded' => say('رُدّ المبلغ', 'Refunded'),
    'closed' => say('مغلق', 'Closed'),
    _ => value,
  };
  String claimKind(String value) => switch (value) {
    'return' => say('طلب إرجاع', 'Return request'),
    'dispute' => say('شكوى على الشحنة', 'Shipment complaint'),
    _ => say('طلب مساعدة', 'Help request'),
  };
}

class ShipmentTrack extends StatelessWidget {
  const ShipmentTrack(this.g, this.created, {super.key});
  final Shipment g;
  final String created;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final state = g.state, now = stepOf(state);
    if (now < 0)
      return Row(
        children: [
          const Icon(Icons.cancel_outlined),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              [
                context.orderState(state),
                if (g.cancelled case final at?) stamp(at),
              ].join(' · '),
              style: t.textTheme.titleMedium,
            ),
          ),
        ],
      );
    final update = switch (g.dispatchPhase) {
      'searching' => context.say(
        'تبحث سين عن مندوب متاح للفرع.',
        'SEEN is finding an available courier.',
      ),
      'review' => context.say(
        'تتابع سين ترتيب استلام الشحنة.',
        'SEEN is coordinating pickup.',
      ),
      'offered' => context.say(
        'أُرسل عرض التوصيل، ولم يتأكد قبوله بعد.',
        'An offer was sent. Acceptance is pending.',
      ),
      'received' => context.say(
        'وصل العرض إلى المندوب وننتظر قبوله.',
        'The courier received the offer. Acceptance is pending.',
      ),
      'accepted' => context.say(
        'بانتظار الاستلام من الفرع. ستتاح المراسلة بعد الاستلام.',
        'Waiting for pickup. Chat opens after collection.',
      ),
      'transit' => context.say(
        'استلم المندوب شحنتك. المراسلة متاحة حتى التسليم.',
        'Your courier has the shipment. Chat is available until delivery.',
      ),
      _ => null,
    };
    return Column(
      children: [
        if (update != null)
          SeenPanel(
            gold: true,
            padding: const EdgeInsets.all(12),
            children: [
              Row(
                children: [
                  const SeenMotorcycleIcon(size: 26, filled: true),
                  const SizedBox(width: 12),
                  Expanded(child: Text(update, style: t.textTheme.bodyMedium)),
                ],
              ),
            ],
          ),
        for (var i = 0; i < shipmentSteps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Icon(
                        i > now
                            ? Icons.radio_button_unchecked
                            : i == now && state == 'failed'
                            ? Icons.error_outline
                            : Icons.check_circle,
                        size: 24,
                        color: i > now
                            ? t.colorScheme.outlineVariant
                            : t.colorScheme.onSurface,
                      ),
                      if (i + 1 < shipmentSteps.length)
                        Expanded(
                          child: Container(
                            width: SeenStyle.glass(context) ? 5 : 3,
                            decoration: SeenStyle.box(
                              context,
                              i < now ? SeenSurface.primary : SeenSurface.field,
                              corners: null,
                              classic: BoxDecoration(
                                color: i < now
                                    ? Seen.gold
                                    : t.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.orderState(
                            i == now
                                ? (g.dispatchPhase == 'searching'
                                      ? 'ready'
                                      : state)
                                : shipmentSteps[i],
                          ),
                          style: i == now
                              ? t.textTheme.titleMedium
                              : t.textTheme.bodyMedium!.copyWith(
                                  color: i > now ? t.colorScheme.outline : null,
                                ),
                        ),
                        if (i <= now)
                          if (i == 0 ? created : g.reached(i) case final at?)
                            Text(stamp(at), style: t.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

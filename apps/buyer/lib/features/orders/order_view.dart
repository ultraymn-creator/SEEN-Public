import 'dart:async';

import 'package:seen_design/transit_room.dart';

import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/issues.dart';
import 'package:seen_buyer/core/live_view.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/data/sale_models.dart';
import 'package:seen_buyer/features/product/product_page.dart';
import 'package:seen_buyer/features/cart/sale_frame.dart';
import 'package:seen_buyer/features/cart/shipment_bill.dart';
import 'package:seen_buyer/features/orders/order_controllers.dart';
import 'package:seen_buyer/features/orders/shipment_track.dart';
import 'package:seen_buyer/features/orders/shipment_request.dart';
import 'package:seen_buyer/features/inbox/private_page.dart';

class OrderView extends StatefulWidget {
  const OrderView(this.id, {super.key, this.placed = false});
  final String id;

  /// Opened right after the order was confirmed.
  final bool placed;
  @override
  State<OrderView> createState() => _OrderState();
}

class _OrderState extends State<OrderView> {
  Timer? follow;
  @override
  void initState() {
    super.initState();
    follow = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted ||
          !work.current ||
          !context.shown ||
          work.busy ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed)
        return;
      if (work.order?.shipments.any(
            (g) => !g.delivered && g.state != 'cancelled',
          ) ==
          true)
        work.load();
    });
  }

  Future<void> chat(Shipment g) async {
    if (!work.current) return;
    await context.go<void>(
      TransitRoom(
        id: g.id,
        courier: false,
        current: () => work.current && mounted,
        exchange: (body) => work.messages(g, body),
      ),
      root: true,
    );
    if (mounted && work.current) await work.load();
  }

  late final work = OrderController(widget.id)..load();
  String s(String ar, String en) => context.say(ar, en);
  String money(int minor) => context.cash(minor);

  @override
  void dispose() {
    follow?.cancel();
    work.dispose();
    super.dispose();
  }

  Future<void> send(Future<bool> request) async {
    try {
      if (await request && mounted) context.notice(s('تم الإرسال', 'Sent'));
    } catch (e) {
      if (mounted)
        context.notice(
          e == 422
              ? s(
                  'تغيّرت حالة الشحنة أو البيانات غير مكتملة. راجعها وأعد المحاولة.',
                  'The shipment changed or details are incomplete. Review and retry.',
                )
              : saleFailure(context, e),
        );
    }
  }

  Future<void> cancel(Shipment g) async {
    final ok = await seenConfirm(
      context,
      s('إلغاء هذه الشحنة؟', 'Cancel this shipment?'),
      body: s(
        'تُلغى منتجات ${g.bill.seller} فقط. الشحنات الأخرى في الطلب لا تتأثر.',
        'Only items from ${g.bill.seller} are cancelled. Other shipments stay as they are.',
      ),
      yes: s('إلغاء الشحنة', 'Cancel shipment'),
    );
    if (ok && mounted) await send(work.cancel(g));
  }

  Future<void> ask(Shipment g, String kind) async {
    final request = await seenSheet<ShipmentAsk>(
      context,
      (_) => ShipmentRequest(g, kind),
    );
    if (request != null && mounted) await send(work.ask(g, request));
  }

  Future<void> help(Shipment g) async {
    final delivered = g.delivered;
    final waiting = g.waiting;
    final kind = await seenSheet<String>(
      context,
      (d) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (g.shop != null)
                SeenRow(
                  child: ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: Text(s('راسل المتجر', 'Message the store')),
                    onTap: () => Navigator.pop(d, 'chat'),
                  ),
                ),
              if (waiting)
                SeenRow(
                  kind: SeenSurface.chosen,
                  child: ListTile(
                    leading: const Icon(Icons.hourglass_empty),
                    title: Text(
                      s(
                        'لديك طلب مفتوح على هذه الشحنة. يمكنك فتح طلب آخر بعد إغلاقه.',
                        'You have an open request on this shipment. You can open another once it closes.',
                      ),
                    ),
                  ),
                )
              else ...[
                if (delivered && g.bill.lines.any((l) => g.returnable(l) > 0))
                  SeenRow(
                    child: ListTile(
                      leading: const Icon(Icons.assignment_return_outlined),
                      title: Text(s('إرجاع منتج', 'Return an item')),
                      onTap: () => Navigator.pop(d, 'return'),
                    ),
                  ),
                if (g.state != 'cancelled')
                  SeenRow(
                    child: ListTile(
                      leading: const Icon(Icons.report_outlined),
                      title: Text(
                        s('تقديم شكوى لإدارة سين', 'Send a complaint to SEEN'),
                      ),
                      onTap: () => Navigator.pop(d, 'dispute'),
                    ),
                  ),
                SeenRow(
                  child: ListTile(
                    leading: const Icon(Icons.support_agent),
                    title: Text(s('سؤال لإدارة سين', 'Ask SEEN a question')),
                    onTap: () => Navigator.pop(d, 'support'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (kind == null || !mounted) return;
    if (kind == 'chat') {
      await context.open(
        PrivatePage('chat', shop: g.shop, name: g.bill.seller),
      );
    } else {
      await ask(g, kind);
    }
  }

  Widget claim(Shipment g, Claim c) {
    final t = Theme.of(context).textTheme;
    final line = g.bill.lines.where((l) => l.id == c.line).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SeenRow(
        gap: 0,
        inside: const EdgeInsets.all(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(context.claimKind(c.kind), style: t.titleMedium),
              SeenTag(
                context.orderState(c.status),
                strong: ['open', 'allowed', 'received'].contains(c.status),
              ),
            ],
          ),
          Text(stamp(c.created), style: t.bodySmall),
          if (line != null) Text('${line.title} · ${c.quantity} ${line.unit}'),
          Text(c.body),
          if (c.response != null)
            Text('${s('رد سين', 'SEEN reply')}: ${c.response}'),
          if (c.amount != 0)
            Text('${s('مبلغ الرد', 'Refund')}: ${money(c.amount.abs())}'),
        ],
      ),
      ),
    );
  }

  Widget shipment(Shipment g, String created) {
    final delivered = g.delivered;
    final t = Theme.of(context).textTheme;
    return SeenPanel(
      title: '${g.bill.seller} · ${g.bill.branch}',
      children: [
        Text(
          '${s('شحنة', 'Shipment')} ${ltr('#${g.id}')} · ${context.orderState(g.payment)}',
          style: t.bodySmall,
        ),
        const SizedBox(height: 14),
        ShipmentTrack(g, created),
        if (g.courierChat && work.error == null)
          FilledButton.icon(
            onPressed: () => chat(g),
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text(s('مراسلة المندوب', 'Message courier')),
          ),
        const Divider(),
        ShipmentBill(g.bill),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 8,
            children: [
              for (final line in g.bill.lines)
                TextButton.icon(
                  onPressed: () => context.open(ProductPage(line.offer!)),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text(
                    g.bill.lines.length == 1
                        ? s('عرض المنتج', 'View product')
                        : line.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
        if (g.rating case final rating?) ...[
          const Divider(),
          Row(
            children: [
              Expanded(child: Text(s('تقييمك', 'Your rating'))),
              Stars(rating.stars),
            ],
          ),
          if (rating.body.isNotEmpty) Text(rating.body),
        ],
        if (g.claims.isNotEmpty) ...[
          const Divider(),
          for (final c in g.claims) claim(g, c),
        ],
        const SizedBox(height: 14),
        if (delivered && !g.rated) ...[
          FilledButton.icon(
            onPressed: work.busy ? null : () => ask(g, 'rate'),
            icon: const Icon(Icons.star_outline_rounded),
            label: Text(s('قيّم الشحنة', 'Rate this shipment')),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: work.busy ? null : () => help(g),
          icon: const Icon(Icons.help_outline),
          label: Text(s('مساعدة في الشحنة', 'Help with this shipment')),
        ),
        if (g.state == 'confirmed')
          TextButton(
            style: SeenStyle.button(context, SeenSurface.danger),
            onPressed: work.busy ? null : () => cancel(g),
            child: Text(s('إلغاء الشحنة', 'Cancel shipment')),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => OnReturn(
    work.load,
    child: ListenableBuilder(
      listenable: work,
      builder: (context, _) => SaleFrame(
        onRefresh: work.load,
        error: work.error,
        children: work.order == null ? null : rows(work.order!),
      ),
    ),
  );

  List<Widget> rows(OrderDetail d) {
    final t = Theme.of(context).textTheme;
    final shipments = d.shipments;
    return [
      if (widget.placed)
        SeenPanel(
          children: [
            Row(
              children: [
                const SeenDisc(
                  color: Seen.gold,
                  ink: Seen.ink,
                  kind: SeenSurface.primary,
                  child: Icon(Icons.check),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s('تم تأكيد طلبك', 'Your order is confirmed'),
                        style: t.titleMedium,
                      ),
                      Text(
                        s(
                          'تابع كل شحنة من هنا أو من «طلباتي» في حسابك.',
                          'Track each shipment here or in My orders under Account.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      Text('${s('طلب', 'Order')} ${ltr('#${d.id}')}', style: t.titleLarge),
      Text(stamp(d.created), style: t.bodySmall),
      const SizedBox(height: 14),
      for (final g in shipments) shipment(g, d.created),
      SeenPanel(
        title: s('عنوان التسليم', 'Delivery address'),
        children: [Text(d.destination)],
      ),
      if (shipments.length > 1)
        SeenAmount(
          s('إجمالي الطلب عند التأكيد', 'Order total when placed'),
          money(d.total),
          strong: true,
        ),
    ];
  }
}

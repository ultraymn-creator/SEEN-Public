import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/data/sale_models.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/core/widgets.dart';
import 'package:seen_buyer/features/catalog/product_card.dart';
import 'package:seen_buyer/features/product/product_page.dart';

class CartLine extends StatelessWidget {
  const CartLine(this.line, {super.key, required this.change});
  final CartItem line;

  /// Null while another change is being saved.
  final ValueChanged<int>? change;
  Future<void> type(BuildContext context) async {
    final minimum = line.minimum, most = line.most;
    final key = GlobalKey<FormState>();
    String text = '${line.quantity}';
    int? read() => int.tryParse(digits(text.trim()));
    final n = await showDialog<int>(
      context: context,
      builder: (d) {
        void done() {
          if (key.currentState!.validate()) Navigator.pop(d, read());
        }

        return AlertDialog(
          title: Text(d.say('الكمية', 'Quantity')),
          content: Form(
            key: key,
            child: TextFormField(
              initialValue: text,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(9)],
              decoration: InputDecoration(
                suffixText: line.unit,
                helperText: d.say(
                  'من $minimum إلى $most',
                  'From $minimum to $most',
                ),
              ),
              onChanged: (v) => text = v,
              onFieldSubmitted: (_) => done(),
              validator: (_) {
                final v = read();
                return v == null || v < minimum || v > most
                    ? d.say(
                        'أدخل عددًا من $minimum إلى $most',
                        'Enter a number from $minimum to $most',
                      )
                    : null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(d),
              child: Text(d.say('إلغاء', 'Cancel')),
            ),
            FilledButton(onPressed: done, child: Text(d.say('حفظ', 'Save'))),
          ],
        );
      },
    );
    if (n != null && n != line.quantity) change?.call(n);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context).textTheme;
    final q = line.quantity;
    final remove = IconButton(
      style: SeenStyle.button(context, SeenSurface.danger),
      tooltip: s('إزالة', 'Remove'),
      onPressed: change == null ? null : () => change!(0),
      icon: const Icon(Icons.delete_outline),
    );
    if (!line.listed)
      return Row(
        children: [
          Expanded(
            child: Text(s('عرض لم يعد متاحًا', 'Offer no longer available')),
          ),
          remove,
        ],
      );
    final minimum = line.minimum, most = line.most;
    final factor = line.factor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => context.open(ProductPage(line.offer)),
                child: OfferThumb(line.image),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.title, style: t.bodyLarge),
                    if (line.exchange case final label?)
                      Text(
                        label,
                        textDirection: TextDirection.ltr,
                        style: t.bodySmall,
                      ),
                    if (line.price case final price?)
                      Text(
                        '${context.cash(price)} / ${line.unit}',
                        style: t.bodyMedium,
                      ),
                    if (factor > 1)
                      Text(
                        s(
                          '${q * factor} ${line.baseUnit} في المجموع',
                          '${q * factor} ${line.baseUnit} in total',
                        ),
                        style: t.bodySmall,
                      ),
                  ],
                ),
              ),
              remove,
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              QuantityBar(
                value: TextButton(
                  onPressed: change == null || most < minimum
                      ? null
                      : () => type(context),
                  child: Text(
                    '$q',
                    semanticsLabel: s('الكمية $q، تعديل', 'Quantity $q, edit'),
                  ),
                ),
                onLess: change == null || q <= minimum
                    ? null
                    : () => change!(min(q - 1, max(most, minimum))),
                onMore: change == null || q >= most
                    ? null
                    : () => change!(max(q + 1, minimum)),
              ),
              if (line.total case final total?)
                Text(context.cash(total), style: t.titleMedium),
            ],
          ),
          if (line.total == null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                most < minimum
                    ? s('نفدت الكمية حاليًا', 'Out of stock right now')
                    : q < minimum
                    ? s(
                        'أقل كمية للطلب $minimum ${line.unit}',
                        'Minimum order $minimum ${line.unit}',
                      )
                    : s(
                        'المتاح الآن $most ${line.unit}',
                        '$most ${line.unit} available now',
                      ),
                style: t.labelLarge,
              ),
            ),
        ],
      ),
    );
  }
}

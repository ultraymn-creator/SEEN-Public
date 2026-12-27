import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'feedback.dart';
import 'phone_plan.dart';

class SeenPhoneField extends StatefulWidget {
  const SeenPhoneField({
    super.key,
    required this.label,
    required this.onChanged,
    required this.enabled,
    this.requiredText,
    this.onSubmitted,
  });
  final String label;
  final String? requiredText;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<SeenPhoneField> createState() => _PhoneState();
}

class _PhoneState extends State<SeenPhoneField> {
  PhonePlan plan = PhonePlan.all['YE']!;
  final input = TextEditingController();
  final field = GlobalKey<FormFieldState<String>>();
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void changed(String text) {
    final result = plan.read(text);
    widget.onChanged(result.number ?? '');
  }

  Future<void> choose() async {
    FocusScope.of(context).unfocus();
    final next = await seenSheet<PhonePlan>(context, (_) => _Countries(plan));
    if (!mounted || !widget.enabled || next == null || next == plan) return;
    setState(() => plan = next);
    changed(input.text);
    if (input.text.isNotEmpty) field.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final name = ar ? plan.arabic : plan.english;
    final action = ar ? 'تغيير الدولة' : 'Change country';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 7),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextFormField(
            key: field,
            controller: input,
            enabled: widget.enabled,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            textInputAction: widget.onSubmitted == null
                ? TextInputAction.next
                : TextInputAction.done,
            onFieldSubmitted: widget.onSubmitted == null
                ? null
                : (_) => widget.onSubmitted!(),
            onChanged: changed,
            autocorrect: false,
            enableSuggestions: false,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (_) {
              final total = plan.lengths
                  .map((n) => '$n')
                  .join(ar ? ' أو ' : ' or ');
              return switch (plan.read(input.text).error) {
                null => null,
                PhoneIssue.empty =>
                  widget.requiredText ??
                      (ar ? 'أدخل رقم الهاتف' : 'Enter your phone number'),
                PhoneIssue.short =>
                  ar
                      ? 'الرقم ناقص. عدد الأرقام المطلوب في $name دون المفتاح هو $total.'
                      : 'Too short. $name requires $total digits without the country code.',
                PhoneIssue.long =>
                  ar
                      ? 'الرقم أطول من المسموح في $name. عدد الأرقام دون المفتاح هو $total.'
                      : 'Too long. Enter $total digits for $name without the country code.',
                PhoneIssue.country =>
                  ar
                      ? 'مفتاح الرقم لا يطابق $name. غيّر الدولة أو صحّح المفتاح.'
                      : 'Country code does not match $name. Change country or check the code.',
                PhoneIssue.invalid =>
                  ar
                      ? 'رقم الجوال غير صالح في $name. راجع بداية الرقم والأرقام المدخلة.'
                      : 'Invalid mobile number for $name. Check the prefix and digits.',
              };
            },
            decoration: InputDecoration(
              errorMaxLines: 4,
              border: const OutlineInputBorder(),
              prefixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Tooltip(
                  message: '$action · $name',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: widget.enabled ? choose : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Flag(plan),
                          const SizedBox(width: 6),
                          Text(
                            '+${plan.code}',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const Icon(Icons.expand_more, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag(this.plan);
  final PhonePlan plan;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: Image.asset(
      'flags/${plan.iso}.png',
      package: 'seen_design',
      width: 28,
      height: 21,
      excludeFromSemantics: true,
    ),
  );
}

class _Countries extends StatefulWidget {
  const _Countries(this.selected);
  final PhonePlan selected;
  @override
  State<_Countries> createState() => _CountriesState();
}

class _CountriesState extends State<_Countries> {
  String query = '';
  String fold(String text) =>
      PhonePlan.clean(text)
          .toLowerCase()
          .replaceAll(RegExp('[أإآ]'), 'ا')
          .replaceAll(RegExp('[\u064B-\u065F]'), '');
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String name(PhonePlan p) => ar ? p.arabic : p.english;
    final rows =
        PhonePlan.all.values
            .where(
              (p) =>
                  query.isEmpty ||
                  fold(p.arabic).contains(query) ||
                  fold(p.english).contains(query) ||
                  p.iso.toLowerCase() == query ||
                  p.code.startsWith(
                    query.replaceFirst(RegExp(r'^(\+|00)'), ''),
                  ),
            )
            .toList()
          ..sort((a, b) => name(a).compareTo(name(b)));
    return SafeArea(
      top: false,
      child: FractionallySizedBox(
        heightFactor: .92,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      ar ? 'اختر الدولة أو الإقليم' : 'Country or region',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: ar
                      ? 'اسم الدولة أو مفتاح الاتصال'
                      : 'Country name or calling code',
                ),
                onChanged: (value) => setState(() => query = fold(value)),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: rows.isEmpty
                  ? Center(child: Text(ar ? 'لا توجد نتائج' : 'No results'))
                  : ListView.builder(
                      key: ValueKey(query),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: rows.length,
                      itemBuilder: (context, i) {
                        final p = rows[i];
                        return SeenRow(
                          child: ListTile(
                            title: Text(name(p)),
                            selected: p == widget.selected,
                            trailing: Row(
                              textDirection: TextDirection.ltr,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (p == widget.selected) ...[
                                  const Icon(Icons.check, size: 20),
                                  const SizedBox(width: 6),
                                ],
                                _Flag(p),
                                const SizedBox(width: 6),
                                Text(
                                  '+${p.code}',
                                  textDirection: TextDirection.ltr,
                                ),
                              ],
                            ),
                            onTap: () => Navigator.pop(context, p),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

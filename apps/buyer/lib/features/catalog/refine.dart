import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/discovery_api.dart';

class Refine extends StatefulWidget {
  const Refine(this.values, this.zones, {super.key});
  final Map<String, String> values;
  final List<Region> zones;
  @override
  State<Refine> createState() => _RefineState();
}

class _RefineState extends State<Refine> {
  late final min = TextEditingController(text: widget.values['from']);
  late final max = TextEditingController(text: widget.values['to']);
  late String sort = widget.values['sort'] ?? 'new';
  late String? zone = widget.values['zone_id'];
  late bool available = widget.values['available'] == '1';
  bool invalid = false;
  @override
  void dispose() {
    min.dispose();
    max.dispose();
    super.dispose();
  }

  void apply() {
    final a = digits(min.text.trim()), b = digits(max.text.trim());
    final pattern = RegExp(r'^[0-9]{1,10}(?:\.[0-9]{1,2})?$');
    if ([a, b].any((s) => s.isNotEmpty && !pattern.hasMatch(s)) ||
        (a.isNotEmpty && b.isNotEmpty && double.parse(a) > double.parse(b))) {
      setState(() => invalid = true);
      return;
    }
    Navigator.pop(context, <String, String>{
      if (sort != 'new') 'sort': sort,
      if (zone != null) 'zone_id': zone!,
      if (available) 'available': '1',
      if (a.isNotEmpty) 'from': a,
      if (b.isNotEmpty) 'to': b,
    });
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final t = Theme.of(context);
    Widget field(TextEditingController c, String label) => TextField(
      controller: c,
      textDirection: TextDirection.ltr,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [LengthLimitingTextInputFormatter(13)],
      decoration: InputDecoration(labelText: label),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ar ? 'ترتيب وتصفية' : 'Sort and filter',
                    style: t.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, <String, String>{}),
                  child: Text(ar ? 'إعادة ضبط' : 'Reset'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final item in {
                  'new': ar ? 'الأحدث' : 'Newest',
                  'asc': ar ? 'الأقل سعرًا' : 'Lowest price',
                  'desc': ar ? 'الأعلى سعرًا' : 'Highest price',
                }.entries)
                  ChoiceChip(
                    label: Text(item.value),
                    selected: sort == item.key,
                    onSelected: (_) => setState(() => sort = item.key),
                  ),
              ],
            ),
            SeenSwitchTile(
              adaptive: true,
              contentPadding: EdgeInsets.zero,
              title: Text(ar ? 'المتوفر فقط' : 'In stock only'),
              value: available,
              onChanged: (v) => setState(() => available = v),
            ),
            Text(
              ar ? 'السعر بالريال اليمني' : 'Price in YER',
              style: t.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: field(min, ar ? 'من' : 'Min')),
                const SizedBox(width: 12),
                Expanded(child: field(max, ar ? 'إلى' : 'Max')),
              ],
            ),
            if (invalid)
              Semantics(
                liveRegion: true,
                child: Text(
                  ar
                      ? 'أدخل نطاقًا صحيحًا بمنزلتين عشريتين كحد أقصى.'
                      : 'Enter a valid range with up to two decimal places.',
                ),
              ),
            if (widget.zones.isNotEmpty) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                isExpanded: true,
                borderRadius: SeenStyle.glass(context) ? SeenCurve.menu : null,
                initialValue: widget.zones.any((r) => r.id == zone) ? zone : '',
                decoration: InputDecoration(
                  labelText: ar ? 'منطقة الفرع' : 'Branch area',
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(ar ? 'كل المناطق' : 'All areas'),
                  ),
                  for (final z in widget.zones)
                    DropdownMenuItem(
                      value: z.id,
                      child: Text(z.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (id) => setState(() => zone = id == '' ? null : id),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: apply,
              child: Text(ar ? 'عرض النتائج' : 'Show results'),
            ),
          ],
        ),
      ),
    );
  }
}

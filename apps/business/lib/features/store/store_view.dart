part of '../../main.dart';

typedef StoreAction = void Function(String action, RowData item);

class StoreView extends StatelessWidget {
  const StoreView(
    this.data, {
    super.key,
    required this.section,
    required this.onSection,
    required this.onAction,
    this.current,
  });
  final RowData data;
  final String section;
  final int? current;
  final ValueChanged<String>? onSection;
  final StoreAction? onAction;

  Widget action(
    String key,
    RowData item,
    String title,
    IconData icon, {
    bool primary = false,
  }) {
    final press = onAction == null ? null : () => onAction!(key, item);
    final label = Text(title);
    return primary
        ? FilledButton.icon(onPressed: press, icon: Icon(icon), label: label)
        : TextButton.icon(onPressed: press, icon: Icon(icon), label: label);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.say;
    final branches = data['branches'] as List,
        members = data['members'] as List;
    final titles = {
      'store': s('المتجر', 'Store'),
      'branches': "${s('الفروع', 'Branches')} ${branches.length}",
      'team': "${s('الفريق', 'Team')} ${members.length}",
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeenFilters(titles, selected: section, onSelect: onSection),
        const SizedBox(height: 14),
        ...switch (section) {
          'branches' => branchList(context),
          'team' => team(context),
          _ => profile(context),
        },
      ],
    );
  }

  List<Widget> profile(BuildContext context) {
    final s = context.say, t = Theme.of(context), shop = data['shop'];
    return [
      SeenInkCard(
        child: Row(
          children: [
            ClipRRect(
              borderRadius: SeenRadius.card,
              child: data['logo'] == null
                  ? Container(
                      width: 72,
                      height: 72,
                      decoration: SeenStyle.box(
                        context,
                        SeenSurface.strong,
                        corners: SeenRadius.card,
                        classic: const BoxDecoration(color: Colors.white12),
                      ),
                      child: const Icon(
                        Icons.storefront_outlined,
                        color: Seen.gold,
                        size: 32,
                      ),
                    )
                  : Image.memory(
                      pictureBytes(data['logo']),
                      cacheWidth: 220,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      semanticLabel: s('شعار المتجر', 'Store logo'),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shop['name'],
                    style: t.textTheme.titleLarge?.copyWith(color: Seen.gold),
                  ),
                  if (data['activity'] != null)
                    Text(
                      data['activity'],
                      style: t.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  Text(
                    s('متجر معتمد', 'Approved store'),
                    style: t.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: action(
          'logo',
          shop,
          data['logo'] == null
              ? s('إضافة شعار المتجر', 'Add store logo')
              : s('تغيير شعار المتجر', 'Change store logo'),
          Icons.add_photo_alternate_outlined,
        ),
      ),
      SeenPanel(
        margin: panelGap,
        title: s('وصف المتجر', 'Store description'),
        children: [
          Text(shop['description']),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: action(
              'describe',
              shop,
              s('تعديل الوصف', 'Edit description'),
              Icons.edit_outlined,
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Text(
        s(
          'الشعار والوصف لكل الفروع. اسم المتجر ووثيقته اعتمدتهما الشركة، وتغييرهما عن طريقها.',
          'Logo and description apply to all branches. The company approved the store name and document; contact it to change them.',
        ),
        style: t.textTheme.bodySmall,
      ),
    ];
  }

  List<Widget> branchList(BuildContext context) {
    final s = context.say, t = Theme.of(context);
    final zones = data['zones'] as Map, open = data['open_orders'] as Map;
    final branches = data['branches'] as List,
        members = data['members'] as List;
    return [
      if (branches.isEmpty)
        Text(
          s(
            'أضف أول فرع وحدد منطقته ومعلمًا قريبًا ليصل إليه المندوب.',
            'Add your first branch with its area and a nearby landmark for pickup.',
          ),
        ),
      for (final b in branches)
        Builder(
          builder: (context) {
            final active = b['active'] == 1, orders = open["${b['id']}"] ?? 0;
            final staff = members
                .where((m) => m['branch_id'] == b['id'])
                .length;
            final next = switch (b['setup']) {
              'warehouse' => s('أنشئ مستودع الفرع', 'Create its warehouse'),
              'product' => s('أضف أول منتج', 'Add its first product'),
              'stock' => s(
                'راجع النشر والمخزون: لا يوجد عرض منشور برصيد كافٍ.',
                'Review products: no published offer has enough stock.',
              ),
              _ => null,
            };
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              decoration: SeenStyle.box(
                context,
                b['id'] == current ? SeenSurface.chosen : SeenSurface.card,
                corners: SeenCurve.card,
                classic: BoxDecoration(
                  borderRadius: SeenRadius.card,
                  border: Border.all(
                    color: b['id'] == current
                        ? Seen.gold
                        : t.colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(b['name'], style: t.textTheme.titleMedium),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: SeenStyle.box(
                          context,
                          active ? SeenSurface.primary : SeenSurface.danger,
                          corners: SeenCurve.tag,
                          classic: BoxDecoration(
                            color: active
                                ? Seen.gold.withValues(alpha: .23)
                                : t.colorScheme.errorContainer,
                            borderRadius: SeenRadius.small,
                          ),
                        ),
                        child: Text(
                          active ? s('نشط', 'Active') : s('متوقف', 'Paused'),
                          style: active && SeenStyle.glass(context)
                              ? t.textTheme.labelMedium?.copyWith(
                                  color: Seen.ink,
                                )
                              : t.textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    b['pickup_latitude'] != null &&
                            b['pickup_longitude'] != null
                        ? s('الاستلام · محدّد على الخريطة', 'Pickup · Map pin')
                        : s(
                            'الاستلام · وصف يدوي',
                            'Pickup · Manual directions',
                          ),
                    style: t.textTheme.bodySmall,
                  ),
                  if (b['id'] == current)
                    Text(
                      s('الفرع المفتوح الآن', 'Currently open'),
                      style: t.textTheme.bodySmall,
                    ),
                  const SizedBox(height: 6),
                  Text(
                    "${zones["${b['zone_id']}"] ?? s('منطقة غير مفعّلة حاليًا', 'Area currently unavailable')} · ${b['landmark']}",
                  ),
                  Text(
                    "${s('طلبات مفتوحة', 'Open orders')} $orders · ${s('موظفون', 'Staff')} $staff",
                    style: t.textTheme.bodySmall,
                  ),
                  if (next != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: action(
                        'branch.setup',
                        b,
                        next,
                        Icons.arrow_forward,
                      ),
                    ),
                  const Divider(),
                  Wrap(
                    spacing: 4,
                    children: [
                      if (b['id'] != current)
                        action(
                          'branch.switch',
                          b,
                          s('فتح الفرع', 'Open branch'),
                          Icons.swap_horiz,
                        ),
                      if (zones.isNotEmpty)
                        action(
                          'branch.edit',
                          b,
                          s('تعديل', 'Edit'),
                          Icons.edit_outlined,
                        ),
                      action(
                        'branch.toggle',
                        b,
                        active ? s('إيقاف', 'Pause') : s('تفعيل', 'Activate'),
                        active
                            ? Icons.pause_circle_outline
                            : Icons.play_circle_outline,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      const SizedBox(height: 10),
      if (zones.isEmpty)
        Text(
          s(
            'لا توجد مناطق خدمة مفعّلة. راجع الشركة قبل إضافة فرع.',
            'No active service areas. Contact the company before adding a branch.',
          ),
        )
      else
        action(
          'branch.add',
          const {},
          s('إضافة فرع', 'Add branch'),
          Icons.add,
          primary: true,
        ),
    ];
  }

  List<Widget> team(BuildContext context) {
    final s = context.say, t = Theme.of(context);
    final branches = data['branches'] as List,
        members = data['members'] as List;
    Widget person(RowData m) => SeenRow(
      inside: const EdgeInsetsDirectional.only(start: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.badge_outlined),
        title: Text(
          m['email'],
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
        ),
        subtitle: Text(staffRole(context, m['role'], m['branch_id'])),
        trailing: PopupMenuButton<String>(
          enabled: onAction != null,
          tooltip: s('خيارات الموظف', 'Staff options'),
          onSelected: (v) => onAction!(v, m),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'member.edit',
              child: Text(s('تغيير الصلاحية', 'Change access')),
            ),
            PopupMenuItem(
              value: 'member.remove',
              child: Text(s('إلغاء الصلاحية', 'Revoke access')),
            ),
          ],
        ),
      ),
    );
    final general = members.where((m) => m['branch_id'] == null).toList();
    return [
      SeenPanel(
        margin: panelGap,
        title: s('المالك', 'Owner'),
        children: [
          Text(
            data['owner_email'],
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.start,
          ),
          Text(
            s(
              'صلاحية كاملة على كل الفروع والمالية. لا تُمنح لموظف.',
              'Full access to every branch and finances. Cannot be granted to staff.',
            ),
            style: t.textTheme.bodySmall,
          ),
        ],
      ),
      if (members.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Text(
            s(
              'لم تضف موظفين بعد. كل موظف يرى ما يخص دوره وفرعه فقط.',
              'No staff yet. Each person sees only their role and branch.',
            ),
          ),
        ),
      if (general.isNotEmpty)
        SeenPanel(
          margin: panelGap,
          title: s('على مستوى المتجر', 'Store level'),
          children: [for (final m in general) person(m)],
        ),
      for (final b in branches)
        if (members.any((m) => m['branch_id'] == b['id']))
          SeenPanel(
            margin: panelGap,
            title: "${s('فرع', 'Branch')} · ${b['name']}",
            children: [
              for (final m in members)
                if (m['branch_id'] == b['id']) person(m),
            ],
          ),
      const SizedBox(height: 18),
      action(
        'member.add',
        const {},
        s('منح صلاحية لموظف', 'Grant staff access'),
        Icons.person_add_alt,
        primary: true,
      ),
    ];
  }
}

part of '../../main.dart';

/// Who the courier is, what they earn and where they work. The settings are
/// behind the button above.
class AccountView extends StatelessWidget {
  const AccountView(this.profile, {super.key});

  /// Null until the server has answered once.
  final CourierProfile? profile;
  @override
  Widget build(BuildContext context) {
    final s = context.say, me = profile;
    if (me == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeenProfileCard(
          avatar: CourierPhoto(me),
          name: me.name,
          badge: SeenVerificationBadge(
            verified: me.verified,
            onInk: true,
            subject: s('المندوب', 'Courier'),
          ),
          lines: [
            SeenProfileLine(
              me.phone,
              icon: Icons.phone_outlined,
              direction: TextDirection.ltr,
            ),
            if (me.active)
              SeenProfileLine(
                s('مندوب معتمد ونشط', 'Approved and active courier'),
                icon: Icons.how_to_reg_outlined,
              ),
          ],
        ),
        const SizedBox(height: SeenSpace.m),
        SeenSettingsSection(
          children: [
            SeenSettingsTile(
              icon: Icons.account_balance_wallet_outlined,
              title: s('مستحقاتي', 'Earnings'),
              onTap: () => context.go<void>(const EarningsPage()),
            ),
          ],
        ),
        _Areas(me.areas),
      ],
    );
  }
}

/// Governorates, their districts, then the areas. The company decides them.
class _Areas extends StatelessWidget {
  const _Areas(this.names);
  final List<String> names;
  @override
  Widget build(BuildContext context) {
    final s = context.say, t = Theme.of(context).textTheme;
    final places = groupAreas(names);
    return SeenPanel(
      title: s('مناطق عملك', 'Your areas'),
      children: [
        if (places.isEmpty)
          Text(
            s(
              'لا توجد منطقة مفعّلة لك. راجع الشركة.',
              'No active area. Contact SEEN.',
            ),
          ),
        for (final (i, place) in places.entries.indexed) ...[
          if (i > 0) const Divider(height: SeenSpace.xl),
          Row(
            children: [
              const SeenSymbol(Icons.location_on_outlined),
              const SizedBox(width: SeenSpace.m),
              Expanded(child: Text(place.key, style: t.titleMedium)),
            ],
          ),
          for (final district in place.value.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SeenSpace.l,
                top: SeenSpace.s,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(district.key, style: t.titleSmall),
                  if (district.value.isNotEmpty)
                    Text(district.value.join(' · '), style: t.bodyMedium),
                ],
              ),
            ),
        ],
        const SizedBox(height: SeenSpace.m),
        Text(
          s('الشركة تحدد مناطقك ومهامك.', 'SEEN decides your areas and tasks.'),
          style: t.bodySmall,
        ),
      ],
    );
  }
}

/// The photo of this courier account, and the way to change it. It belongs to
/// the courier alone, even when the same phone is also a customer.
class CourierPhoto extends StatelessWidget {
  const CourierPhoto(this.me, {super.key, this.radius = 36});
  final CourierProfile me;
  final double radius;
  static const _desk = SeenPhotoDesk('delivery');
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: portrait,
    builder: (context, _) => SeenProfileAvatar(
      radius: radius,
      name: me.name,
      image: portrait.image,
      busy: portrait.busy && portrait.image == null,
      onEdit: () => seenEditPhoto(
        context,
        desk: _desk,
        has: portrait.has,
        save: portrait.save,
        remove: portrait.remove,
        live: sameCourier(),
      ),
    ),
  );
}

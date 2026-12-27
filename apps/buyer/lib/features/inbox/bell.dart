import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/customer.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/inbox/private_page.dart';

class Bell extends StatelessWidget {
  const Bell({super.key});
  @override
  Widget build(BuildContext c) => ListenableBuilder(
    listenable: customer,
    builder: (c, _) => IconButton(
      tooltip: c.say('الإشعارات', 'Notifications'),
      onPressed: () => c.open(const PrivatePage('alerts')),
      icon: Badge.count(
        count: customer.unread,
        isLabelVisible: customer.unread > 0,
        backgroundColor: Seen.gold,
        textColor: Seen.ink,
        child: const Icon(Icons.notifications_none),
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:seen_design/seen_design.dart';

import 'package:seen_buyer/core/customer.dart';
import 'package:seen_buyer/core/words.dart';
import 'package:seen_buyer/features/account/requests_page.dart';
import 'package:seen_buyer/features/cart/purchase_page.dart';

/// Short answers that open in place, and the way to ask about an order.
class NavigationGuide extends StatelessWidget {
  const NavigationGuide({super.key, this.scroll});

  /// Keeps the position of a guest between two starts.
  final ScrollController? scroll;
  @override
  Widget build(BuildContext context) {
    final tr = context.say;
    final entries = [
      (
        tr('كيف أطلب؟', 'How do I order?'),
        tr(
          'أضف المنتجات إلى السلة، اختر عنوانك، ثم راجع الطلب. ترى رسوم التوصيل والمبلغ النهائي قبل أن تؤكد، ولا يُرسل شيء قبل التأكيد.',
          'Add products to your cart, choose an address and review. You see delivery charges and the final amount before you confirm, and nothing is sent until you do.',
        ),
      ),
      (
        tr('الدفع والتوصيل', 'Payment and delivery'),
        tr(
          'الدفع نقدًا عند التسليم. يوصل الطلب مندوبو سين. إذا طلبت من أكثر من فرع تصلك كل مجموعة في شحنة مستقلة ولها حالة خاصة بها.',
          'You pay in cash on delivery. SEEN couriers deliver. Orders from several branches arrive as separate shipments, each with its own status.',
        ),
      ),
      (
        tr('أسعار الجملة', 'Wholesale prices'),
        tr(
          'إذا كان للمنتج سعر جملة تظهر شرائح الكمية في صفحته. اضغط الشريحة أو غيّر الكمية ليُحسب السعر مباشرة.',
          'If a product has wholesale prices, its page lists the quantity ranges. Tap a range or change the quantity to see the price at once.',
        ),
      ),
      (
        tr('الإلغاء والإرجاع والشكاوى', 'Cancelling, returns and complaints'),
        tr(
          'افتح الطلب من «طلباتي». يمكنك إلغاء الشحنة قبل أن يبدأ المتجر تجهيزها. وبعد التسليم اضغط «مساعدة في الشحنة» لطلب إرجاع أو تقديم شكوى، ويظهر الرد في صفحة الطلب.',
          'Open the order in My orders. You can cancel a shipment before the store starts preparing it. After delivery, use Help with this shipment to request a return or complain. Replies appear on the order page.',
        ),
      ),
      (
        tr('ما يُحفظ على جهازك', 'What stays on your device'),
        tr(
          'اللغة والمظهر لكل من يستخدم الجهاز. والمنطقة المختارة وأرقام آخر المنتجات التي شاهدتها، ولكل حساب سجله ولا يظهر لحساب آخر. ومن دون تسجيل دخول تُحفظ هنا المفضلة وموضع التصفح أيضًا في سجل الزائر. قائمة المشاهدة ليست جزءًا من حسابك على الخادم، ويمكنك مسحها من الإعدادات ثم الخصوصية.',
          'Language and appearance, for everyone on this device. The chosen area and the numbers of recently viewed products, in a separate record for each account that no other account is shown. Signed out, favorites and browsing position are kept here too, in the guest record. The viewed list is not part of your account on the server, and you can clear it in Settings, under Privacy.',
        ),
      ),
      (
        tr('ما يُحفظ في حسابك', 'What stays in your account'),
        tr(
          'اسمك ورقم هاتفك وصورتك وعناوينك ومفضلتك ومحادثاتك وطلباتك. صورتك لا تظهر لأحد غيرك. يظهر عنوانك وهاتفك للمندوب أثناء توصيل طلبك.',
          'Your name, phone, photo, addresses, favorites, conversations and orders. Only you see your photo. The courier sees your address and phone while delivering your order.',
        ),
      ),
      (
        tr('المنطقة والاتصال', 'Area and connection'),
        tr(
          'اختيار المنطقة أعلى الرئيسية يعرض منتجات الفروع فيها فقط. تحتاج المنتجات إلى اتصال بخادم سين، وتعذّر الاتصال لا يعني أن السوق فارغ.',
          'The area at the top of Home limits products to branches there. Products need a connection to SEEN, and a connection error does not mean the market is empty.',
        ),
      ),
    ];
    // Two of the answers are about what is kept and who sees it.
    bool privacy(int i) => i == 4 || i == 5;
    return SeenSettingsPage(
      title: tr('المساعدة والدعم', 'Help and support'),
      controller: scroll,
      children: [
        if (customer.signed)
          SeenSettingsSection(
            title: tr('خدمة العملاء', 'Customer service'),
            children: [
              SeenSettingsTile(
                icon: Icons.support_agent,
                title: tr('مساعدة في طلب', 'Help with an order'),
                detail: tr(
                  'افتح الطلب واختر «مساعدة في الشحنة»',
                  'Open the order and choose Help with this shipment',
                ),
                onTap: () => context.open(const Purchase('orders')),
              ),
              SeenSettingsTile(
                icon: Icons.assignment_outlined,
                title: tr('طلباتك السابقة للدعم', 'Your support requests'),
                onTap: () => context.open(const RequestsPage()),
              ),
            ],
          ),
        SeenHelpSection(
          [
            for (final (i, e) in entries.indexed)
              if (!privacy(i)) e,
          ],
          id: 'guide',
          title: tr('الأسئلة الشائعة', 'Common questions'),
        ),
        SeenHelpSection(
          [
            for (final (i, e) in entries.indexed)
              if (privacy(i)) e,
          ],
          id: 'privacy',
          title: tr('خصوصيتك', 'Your privacy'),
        ),
        SeenSettingsSection(
          children: [
            SeenSettingsTile(
              icon: Icons.info_outline,
              title: tr('تراخيص البرمجيات', 'Software licenses'),
              onTap: () => showLicensePage(
                context: context,
                useRootNavigator: true,
                applicationName: tr('سين', 'SEEN'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

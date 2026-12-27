part of '../../main.dart';

/// The last tab: this branch, the whole store, then the merchant's account.
class StoreMenu extends StatelessWidget {
  const StoreMenu(
    this.shop, {
    super.key,
    required this.branch,
    required this.owner,
    required this.stock,
    required this.onSwitch,
    required this.onWarehouses,
    required this.onFinance,
    required this.onManage,
    required this.onInbox,
    this.onAccount,
  });
  final RowData shop;
  final RowData? branch;

  /// [stock] is true for whoever may see the warehouses.
  final bool owner, stock;
  final VoidCallback onSwitch, onWarehouses, onFinance, onInbox;
  final VoidCallback? onAccount;
  final ValueChanged<String> onManage;

  @override
  Widget build(BuildContext context) {
    final s = context.say, place = branch;
    return SeenBody(
      child: ListView(
        key: const PageStorageKey('store'),
        padding: EdgeInsets.fromLTRB(
          SeenSpace.l,
          SeenSpace.l,
          SeenSpace.l,
          SeenSpace.l + SeenStyle.under(context),
        ),
        children: [
          if (place != null)
            SeenPanel(
              title: place['name'],
              children: [
                if (place['landmark'] != null) Text(place['landmark']),
                SeenMenuRow(
                  Icons.swap_horiz,
                  s('تبديل الفرع', 'Switch branch'),
                  onSwitch,
                ),
                if (stock)
                  SeenMenuRow(
                    Icons.warehouse_outlined,
                    s('مستودعات الفرع', 'Branch warehouses'),
                    onWarehouses,
                  ),
              ],
            )
          else if (owner)
            FirstBranchWelcome(onCreate: () => onManage('first')),
          if (owner)
            SeenPanel(
              title: place == null
                  ? s('إدارة المتجر', 'Store management')
                  : s('المتجر · جميع الفروع', 'Store · All branches'),
              children: [
                SeenMenuRow(
                  Icons.payments_outlined,
                  s('المبيعات والمستحقات', 'Sales and earnings'),
                  onFinance,
                  detail: s(
                    'التقارير والعمولات والدفعات',
                    'Reports, commission, payments',
                  ),
                ),
                SeenMenuRow(
                  Icons.settings_outlined,
                  s('المتجر والفروع والفريق', 'Store, branches and team'),
                  () => onManage('store'),
                ),
                SeenMenuRow(
                  Seen.chat,
                  s('رسائل المتجر العامة', 'General store inbox'),
                  onInbox,
                  detail: s(
                    'رسائل غير مرتبطة بعرض فرع',
                    'Messages without a branch offer',
                  ),
                ),
              ],
            ),
          SeenPanel(
            title: s('حسابك', 'Your account'),
            children: [
              SeenMenuRow(
                Icons.manage_accounts_outlined,
                s('الحساب والإعدادات', 'Account and settings'),
                onAccount ?? () => context.go<void>(AccountPage(shop: shop)),
                detail: s(
                  'الأمان واللغة والمظهر والمساعدة',
                  'Security, language, help',
                ),
              ),
              SeenMenuRow(
                Icons.storefront_outlined,
                s('متاجري', 'My stores'),
                () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FirstBranchWelcome extends StatelessWidget {
  const FirstBranchWelcome({super.key, required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final s = context.say;
    final theme = Theme.of(context);
    return SeenPanel(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: SeenStyle.box(
              context,
              SeenSurface.chosen,
              corners: BorderRadius.circular(30),
              classic: const BoxDecoration(
                color: Seen.gold,
                shape: BoxShape.circle,
              ),
            ),
            child: Icon(
              Icons.add_business_outlined,
              size: 32,
              color: SeenStyle.glass(context)
                  ? theme.colorScheme.onSurface
                  : Seen.ink,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            s('أهلًا بك في متجرك', 'Welcome to your store'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          s(
            'حدّد موقع فرعك ليعرف المندوب أين يستلم الطلبات. بعد الحفظ ستفتح صفحة الفرع لإضافة منتجاتك وإدارة طلباتك.',
            'Tell couriers where to collect orders. After saving, your branch will open so you can add products and manage orders.',
          ),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add),
          label: Text(
            s('إنشاء فرعك الأول', 'Create your first branch'),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

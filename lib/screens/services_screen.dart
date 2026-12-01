import 'package:material_ui/material_ui.dart';

import '../models/service_item.dart';
import '../services/auth_service.dart';
import '../services/service_repository.dart';
import '../theme/app_theme.dart';
import '../utils/service_catalog.dart';
import '../widgets/common.dart';
import '../widgets/service_card.dart';
import 'home_screen.dart';
import 'service_form_sheet.dart';

/// Page 4: Service management (CRUD).
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _repo = ServiceRepository.instance;
  late final Stream<List<ServiceItem>> _stream = _repo.watchAll();
  final _search = TextEditingController();
  String _query = '';
  String? _category; // null = All

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // ---------- CRUD handlers ----------

  Future<void> _create() async {
    final item = await showServiceForm(context);
    if (item == null || !mounted) return;
    await _run(() => _repo.add(item), '"${item.title}" added');
  }

  Future<void> _edit(ServiceItem existing) async {
    final item = await showServiceForm(context, existing: existing);
    if (item == null || !mounted) return;
    await _run(() => _repo.update(item), '"${item.title}" updated');
  }

  Future<void> _toggle(ServiceItem item) async {
    final next = item.copyWith(available: !item.available);
    await _run(() => _repo.update(next),
        next.available ? '"${item.title}" is open again' : '"${item.title}" paused');
  }

  Future<void> _delete(ServiceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const IconBubble(
          icon: Icons.delete_outline,
          color: AppColors.error,
          background: AppColors.roseLight,
          size: 60,
        ),
        title: const Text('Delete service?'),
        content: Text(
          '"${item.title}" will be permanently removed. This cannot be undone.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(110, 48),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() => _repo.delete(item.id), '"${item.title}" deleted');
  }

  Future<void> _run(Future<void> Function() op, String successMsg) async {
    try {
      await op();
      if (mounted) showSnack(context, successMsg);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not save: $e', error: true);
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can log back in anytime.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Stay')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (confirmed != true) return;
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  // ---------- UI ----------

  List<ServiceItem> _filter(List<ServiceItem> all) {
    final q = _query.toLowerCase();
    return all.where((s) {
      final matchesCat = _category == null || s.category == _category;
      final matchesQuery = q.isEmpty ||
          s.title.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.currentUser?.email ?? '';
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        backgroundColor: AppColors.lavender,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add service',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: StreamBuilder<List<ServiceItem>>(
          stream: _stream,
          builder: (context, snap) {
            final all = snap.data ?? const <ServiceItem>[];
            final visible = _filter(all);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      sliver: SliverList.list(children: [
                        _Header(email: email, onLogout: _logout),
                        const SizedBox(height: 18),
                        _SummaryRow(items: all),
                        const SizedBox(height: 18),
                        _searchField(),
                        const SizedBox(height: 12),
                        _categoryChips(),
                        const SizedBox(height: 16),
                      ]),
                    ),
                    ..._body(snap, all, visible),
                    const SliverToBoxAdapter(child: SizedBox(height: 96)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _body(AsyncSnapshot<List<ServiceItem>> snap,
      List<ServiceItem> all, List<ServiceItem> visible) {
    if (snap.hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load services',
            message: '${snap.error}',
          ),
        ),
      ];
    }
    if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (all.isEmpty) {
      return [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            icon: Icons.pets,
            title: 'No services yet',
            message: 'Tap "Add service" to create your first pet-care service.',
          ),
        ),
      ];
    }
    if (visible.isEmpty) {
      return [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyState(
            icon: Icons.search_off,
            title: 'No matches',
            message: 'Try another search or category.',
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 380,
            mainAxisExtent: 196,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: visible.length,
          itemBuilder: (_, i) {
            final item = visible[i];
            return ServiceCard(
              key: ValueKey(item.id),
              item: item,
              onAction: (a) => switch (a) {
                ServiceAction.edit => _edit(item),
                ServiceAction.toggle => _toggle(item),
                ServiceAction.delete => _delete(item),
              },
            );
          },
        ),
      ),
    ];
  }

  Widget _searchField() => TextField(
        controller: _search,
        onChanged: (v) => setState(() => _query = v.trim()),
        decoration: InputDecoration(
          hintText: 'Search services...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _search.clear();
                    setState(() => _query = '');
                  },
                ),
        ),
      );

  Widget _categoryChips() {
    Widget chip(String label, String? value, Color color, Color light) {
      final selected = _category == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          selectedColor: color,
          backgroundColor: light,
          labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.ink),
          onSelected: (_) => setState(() => _category = value),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          chip('All', null, AppColors.ink, Colors.white),
          for (final e in kCategories.entries)
            chip(e.key, e.key, e.value.color, e.value.light),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String email;
  final VoidCallback onLogout;
  const _Header({required this.email, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    return Row(
      children: [
        const IconBubble(icon: Icons.pets, size: 52),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$greeting!', style: text.headlineSmall),
              Text(email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(color: AppColors.inkSoft)),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Log out',
          onPressed: onLogout,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.roseLight,
            foregroundColor: AppColors.error,
          ),
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final List<ServiceItem> items;
  const _SummaryRow({required this.items});

  @override
  Widget build(BuildContext context) {
    final open = items.where((s) => s.available).length;
    final cats = items.map((s) => s.category).toSet().length;
    return Row(
      children: [
        _Stat('Services', '${items.length}', Icons.grid_view_rounded,
            AppColors.lavender, AppColors.lavenderLight),
        const SizedBox(width: 12),
        _Stat('Open', '$open', Icons.check_circle_outline, AppColors.mint,
            AppColors.mintLight),
        const SizedBox(width: 12),
        _Stat('Categories', '$cats', Icons.category_outlined, AppColors.peach,
            AppColors.peachLight),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color light;
  const _Stat(this.label, this.value, this.icon, this.color, this.light);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: light,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.inkSoft)),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const _EmptyState(
      {required this.icon, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.lavenderLight, AppColors.peachLight],
              ),
            ),
            child: Icon(icon, size: 52, color: AppColors.lavender),
          ),
          const SizedBox(height: 18),
          Text(title, style: text.titleLarge),
          const SizedBox(height: 6),
          Text(message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}

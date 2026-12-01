import 'package:material_ui/material_ui.dart';

import '../models/service_item.dart';
import '../theme/app_theme.dart';
import '../utils/service_catalog.dart';

enum ServiceAction { edit, toggle, delete }

/// Card showing one service in the grid.
class ServiceCard extends StatelessWidget {
  final ServiceItem item;
  final void Function(ServiceAction action) onAction;
  const ServiceCard({super.key, required this.item, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final style = styleFor(item.category);
    final text = Theme.of(context).textTheme;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => onAction(ServiceAction.edit),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: style.light, width: 2),
            boxShadow: [
              BoxShadow(
                color: style.color.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Opacity(
            opacity: item.available ? 1 : 0.6,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 6, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: style.light,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(iconFor(item.iconKey),
                            color: style.color, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium),
                            const SizedBox(height: 4),
                            _CategoryTag(item.category, style),
                          ],
                        ),
                      ),
                      _menu(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium
                          ?.copyWith(color: AppColors.inkSoft, height: 1.35),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Row(
                      children: [
                        _Meta(Icons.payments_outlined,
                            'RM ${item.price.toStringAsFixed(item.price % 1 == 0 ? 0 : 2)}'),
                        const SizedBox(width: 14),
                        _Meta(Icons.schedule, '${item.durationMins} min'),
                        const Spacer(),
                        _AvailabilityDot(item.available),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _menu() => PopupMenuButton<ServiceAction>(
        tooltip: 'Options',
        icon: const Icon(Icons.more_vert, color: AppColors.inkSoft),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onSelected: onAction,
        itemBuilder: (_) => [
          const PopupMenuItem(
            value: ServiceAction.edit,
            child: ListTile(
                leading: Icon(Icons.edit_outlined), title: Text('Edit')),
          ),
          PopupMenuItem(
            value: ServiceAction.toggle,
            child: ListTile(
              leading: Icon(item.available
                  ? Icons.pause_circle_outline
                  : Icons.play_circle_outline),
              title: Text(item.available ? 'Mark unavailable' : 'Mark available'),
            ),
          ),
          const PopupMenuItem(
            value: ServiceAction.delete,
            child: ListTile(
              leading: Icon(Icons.delete_outline, color: AppColors.error),
              title: Text('Delete', style: TextStyle(color: AppColors.error)),
            ),
          ),
        ],
      );
}

class _CategoryTag extends StatelessWidget {
  final String label;
  final CategoryStyle style;
  const _CategoryTag(this.label, this.style);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: style.light,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color.lerp(style.color, AppColors.ink, 0.35))),
      );
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Meta(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 16, color: AppColors.lavender),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.ink)),
        ],
      );
}

class _AvailabilityDot extends StatelessWidget {
  final bool available;
  const _AvailabilityDot(this.available);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: available ? AppColors.success : AppColors.inkSoft,
            ),
          ),
          const SizedBox(width: 5),
          Text(available ? 'Open' : 'Paused',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: available ? AppColors.success : AppColors.inkSoft)),
        ],
      );
}

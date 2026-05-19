import 'package:flutter/material.dart';
import '../models/emergency_model.dart';
import '../constants/app_colors.dart';
import '../utils/helpers.dart';

/// Tile showing a single past emergency event
class EmergencyHistoryTile extends StatelessWidget {
  final EmergencyModel emergency;
  final VoidCallback? onTap;

  const EmergencyHistoryTile({
    super.key,
    required this.emergency,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = emergency.isActive;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.glassBorder,
            width: isActive ? 1 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (isActive ? AppColors.primary : AppColors.success)
                    .withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isActive ? Icons.warning_rounded : Icons.check_circle_outline,
                color: isActive ? AppColors.primary : AppColors.success,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        isActive ? 'ACTIVE EMERGENCY' : 'Emergency',
                        style: TextStyle(
                          color: isActive ? AppColors.primary : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: isActive ? 1 : 0,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        Helpers.timeAgo(emergency.triggeredAt),
                        style: const TextStyle(
                            color: AppColors.textHint, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${emergency.notifiedContacts.length} contacts notified',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                  if (emergency.audioUrl != null)
                    const Text(
                      '• Audio recorded',
                      style: TextStyle(color: AppColors.info, fontSize: 11),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

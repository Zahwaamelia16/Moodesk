import 'package:flutter/material.dart';

import '../models/task.dart';

class AppColors {
  // Palet biru Moodesk, disamakan dengan rancangan UI/UX Check-in.
  static const primary = Color(0xFF255CDC);
  static const primaryDark = Color(0xFF1F4FC0);
  static const purple = Color(0xFF5D78DD);
  static const background = Color(0xFFF4F5FC);
  static const ink = Color(0xFF0F1729);
  static const muted = Color(0xFF8792A5);
  static const border = Color(0xFFDFE6F1);
  static const blueSoft = Color(0xFFEFF6FF);
  static const buttonStart = Color(0xFF387AED);
  static const buttonDisabled = Color(0xFFB6CBF4);
  static const disabledText = Color(0xFF6F83AE);
  static const radioBorder = Color(0xFFC9D4E3);
  static const energyInactive = Color(0xFFCBD5E1);
  static const purpleSoft = Color(0xFFF0EEFF);
  static const green = Color(0xFF22A06B);
  static const greenSoft = Color(0xFFE8F8F0);
  static const red = Color(0xFFE45C68);
  static const redSoft = Color(0xFFFFEEF0);
  static const yellow = Color(0xFFE5A331);
  static const yellowSoft = Color(0xFFFFF6E5);
  static const slateSoft = Color(0xFFF0F2F7);
}


class MoodeskThemeColors {
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color text(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  static Color muted(BuildContext context) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  static Color surface(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color border(BuildContext context) {
    return isDark(context)
        ? const Color(0xFF374151)
        : AppColors.border;
  }

  static Color softBlue(BuildContext context) {
    return isDark(context)
        ? const Color(0xFF263A5B)
        : AppColors.blueSoft;
  }
}


class MoodeskMark extends StatelessWidget {
  const MoodeskMark({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mood_happy.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'Maskot Moodesk',
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            color: Colors.white,
          ),
        );
      },
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(subtitle!, style: TextStyle(color: MoodeskThemeColors.muted(context), height: 1.35)),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MoodeskThemeColors.text(context))),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(actionLabel!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
      ],
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color,});

  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? MoodeskThemeColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MoodeskThemeColors.border(context).withValues(alpha: 0.8),
        ),
      ),
      child: child,
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.label, required this.color, required this.background, this.icon});

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.isFullWidth = true});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.buttonDisabled,
        disabledForegroundColor: AppColors.disabledText,
        minimumSize: const Size(0, 53),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
    );
    return isFullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, required this.description, this.icon = Icons.inbox_rounded});

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: MoodeskThemeColors.softBlue(context), shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: MoodeskThemeColors.text(context))),
          const SizedBox(height: 5),
          Text(description, textAlign: TextAlign.center, style: TextStyle(color: MoodeskThemeColors.muted(context), height: 1.4, fontSize: 12)),
        ],
      ),
    );
  }
}

String formatShortDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${date.day} ${months[date.month - 1]}';
}

String deadlineLabel(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final due = DateTime(date.year, date.month, date.day);
  final days = due.difference(today).inDays;
  if (days == 0) return 'Hari ini';
  if (days == 1) return 'Besok';
  if (days == -1) return 'Kemarin';
  return formatShortDate(date);
}

String priorityLabel(PriorityCategory category) {
  switch (category) {
    case PriorityCategory.doFirst:
      return 'Do First';
    case PriorityCategory.schedule:
      return 'Schedule';
    case PriorityCategory.limit:
      return 'Limit';
    case PriorityCategory.reduce:
      return 'Reduce';
  }
}

Color priorityColor(PriorityCategory category) {
  switch (category) {
    case PriorityCategory.doFirst:
      return AppColors.red;
    case PriorityCategory.schedule:
      return AppColors.primary;
    case PriorityCategory.limit:
      return AppColors.yellow;
    case PriorityCategory.reduce:
      return AppColors.muted;
  }
}

Color priorityBackground(PriorityCategory category) {
  switch (category) {
    case PriorityCategory.doFirst:
      return AppColors.redSoft;
    case PriorityCategory.schedule:
      return AppColors.blueSoft;
    case PriorityCategory.limit:
      return AppColors.yellowSoft;
    case PriorityCategory.reduce:
      return AppColors.slateSoft;
  }
}



class TaskListTile extends StatelessWidget {
  const TaskListTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
    this.compact = false,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = MoodeskThemeColors.isDark(context);

    return Container(
      margin: EdgeInsets.only(bottom: compact ? 8 : 10),
      child: AnimatedOpacity(
        opacity: task.isDone ? 0.58 : 1.0,
        duration: const Duration(milliseconds: 250),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(17),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(17),
            child: Container(
              padding: EdgeInsets.all(compact ? 12 : 14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: MoodeskThemeColors.border(context),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // CHECKBOX STATUS TUGAS
                  IconButton(
                    onPressed: onToggle,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    visualDensity: VisualDensity.compact,
                    tooltip: task.isDone
                        ? 'Tandai belum selesai'
                        : 'Tandai selesai',
                    icon: Container(
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        color: task.isDone
                            ? AppColors.green
                            : colors.surface,
                        border: Border.all(
                          color: task.isDone
                              ? AppColors.green
                              : (isDark
                                  ? const Color(0xFF64748B)
                                  : const Color(0xFFD5DCEB)),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: task.isDone
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 16,
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(width: 11),

                  // DETAIL TUGAS
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: task.isDone
                                ? colors.onSurfaceVariant
                                : colors.onSurface,
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          task.subject,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            InfoPill(
                              label:
                                  'Deadline ${deadlineLabel(task.deadline)}',
                              color: Colors.white,
                              background: task.isOverdue
                                  ? AppColors.red
                                  : AppColors.primary,
                              icon: Icons.calendar_today_rounded,
                            ),

                            InfoPill(
                              label: 'Kompleksitas ${task.complexity}',
                              color: Colors.white,
                              background: AppColors.purple,
                              icon: Icons.layers_rounded,
                            ),

                            InfoPill(
                              label: priorityLabel(task.priorityCategory),
                              color: priorityColor(task.priorityCategory),
                              background:
                                  priorityBackground(task.priorityCategory),
                            ),

                            if (task.isDone)
                              const InfoPill(
                                label: 'Selesai',
                                color: AppColors.green,
                                background: AppColors.greenSoft,
                              )
                            else
                              const InfoPill(
                                label: 'Belum selesai',
                                color: AppColors.primary,
                                background: AppColors.blueSoft,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // MENU EDIT DAN HAPUS
                  if (!compact)
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                      onSelected: (value) {
                        if (value == 'edit') onEdit();
                        if (value == 'delete') onDelete();
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Ubah tugas'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus tugas'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

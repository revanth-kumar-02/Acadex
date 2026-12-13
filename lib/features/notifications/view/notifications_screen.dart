import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';
  final List<_NotificationItem> _items = [
    _NotificationItem(
      group: 'Today',
      category: 'Assignment',
      time: '10:30 AM',
      title: 'New assignment posted',
      body: 'Revanth shared a Network Security Assignment with the class.',
      icon: Icons.assignment_outlined,
      iconBg: AppTheme.softSage,
      isUnread: true,
    ),
    _NotificationItem(
      group: 'Today',
      category: 'Notes',
      time: '9:15 AM',
      title: 'New study material uploaded',
      body: 'Unit 3 — Computer Networks notes are now available.',
      icon: Icons.picture_as_pdf_outlined,
      iconBg: const Color(0xFFF3EFE9),
      isUnread: true,
    ),
    _NotificationItem(
      group: 'Yesterday',
      category: 'Announcement',
      time: 'Yesterday',
      title: 'Class announcement',
      body: 'Placement training will take place in Seminar Hall 2 tomorrow.',
      icon: Icons.campaign_outlined,
      iconBg: const Color(0xFFFDF3E7),
      isUnread: false,
    ),
    _NotificationItem(
      group: 'Yesterday',
      category: 'Assignment',
      time: 'Yesterday',
      title: 'New assignment posted',
      body: 'CPU Scheduling Lab Report has been shared with the class.',
      icon: Icons.assignment_outlined,
      iconBg: AppTheme.softSage,
      isUnread: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final unreadCount = _items.where((i) => i.isUnread).length;
    final visible = _filter == 'Unread'
        ? _items.where((i) => i.isUnread).toList()
        : _items;
    final today = visible.where((i) => i.group == 'Today').toList();
    final yesterday = visible.where((i) => i.group == 'Yesterday').toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(child: ClassBrandHeader()),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      setState(() {
                        for (final item in _items) {
                          item.isUnread = false;
                        }
                      });
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.softSage,
                      foregroundColor: AppTheme.textPrimary,
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    icon: const Icon(Icons.done_all_rounded, size: 16),
                    label: const Text('Mark all read'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE6B8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${unreadCount.toString().padLeft(2, '0')} unread',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    '2nd Year CSE',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Stay updated with your class',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: ['All', 'Unread'].map((label) {
                  final selected = _filter == label;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    selectedColor: AppTheme.forestDark,
                    backgroundColor: AppTheme.surface,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppTheme.textPrimary,
                    ),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: selected ? AppTheme.forestDark : AppTheme.border,
                      ),
                    ),
                    onSelected: (_) => setState(() => _filter = label),
                  );
                }).toList(),
              ),
              if (today.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Recent',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...today.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _NotificationCard(item: item),
                  ),
                ),
              ],
              if (yesterday.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text(
                  'Yesterday',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ...yesterday.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _NotificationCard(item: item),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationItem {
  _NotificationItem({
    required this.group,
    required this.category,
    required this.time,
    required this.title,
    required this.body,
    required this.icon,
    required this.iconBg,
    required this.isUnread,
  });

  final String group;
  final String category;
  final String time;
  final String title;
  final String body;
  final IconData icon;
  final Color iconBg;
  bool isUnread;
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final _NotificationItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: item.iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, size: 20, color: AppTheme.textPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.time,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    if (item.isUnread) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFD97706),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

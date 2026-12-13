import 'package:acadex/core/constants/app_constants.dart';
import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  String _selectedStatus = 'All';
  String _selectedSubject = 'All Subjects';
  String _searchQuery = '';

  static const _statuses = ['All', 'Upcoming', 'Overdue'];
  static const _subjects = [
    'All Subjects',
    'Computer Networks',
    'Operating Systems',
    'Software Engineering',
  ];

  static const _items = [
    _AssignmentItem(
      subject: 'Computer Networks',
      status: 'Upcoming',
      title: 'Network Security Assignment',
      assigned: 'Assigned: 20 June',
      deadline: '27 June | 4 days remaining',
      footer: 'PDF · Posted by Student',
      isOverdue: false,
    ),
    _AssignmentItem(
      subject: 'Operating Systems',
      status: 'Upcoming',
      title: 'CPU Scheduling Lab Report',
      assigned: 'Assigned: 21 June',
      deadline: '29 June | 6 days remaining',
      footer: 'Posted by Student',
      isOverdue: false,
    ),
    _AssignmentItem(
      subject: 'Computer Networks',
      status: 'Overdue',
      title: 'Routing Protocols Summary',
      assigned: 'Assigned: 15 June',
      deadline: '18 June | Overdue',
      footer: 'PDF · Posted by Student',
      isOverdue: true,
    ),
    _AssignmentItem(
      subject: 'Software Engineering',
      status: 'Upcoming',
      title: 'Software Testing Documentation',
      assigned: 'Assigned: 22 June',
      deadline: '30 June | 7 days remaining',
      footer: 'Posted by Student',
      isOverdue: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((item) {
      final matchesStatus =
          _selectedStatus == 'All' || item.status == _selectedStatus;
      final matchesSubject =
          _selectedSubject == 'All Subjects' ||
          item.subject == _selectedSubject;
      final matchesQuery =
          _searchQuery.isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.subject.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesStatus && matchesSubject && matchesQuery;
    }).toList();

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
                  FilledButton.icon(
                    onPressed: () =>
                        context.push(AppConstants.createAssignmentRoute),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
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
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Create'),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppTheme.border),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.go(AppConstants.notificationsRoute),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.notifications_none_rounded,
                          color: AppTheme.textPrimary,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Text(
                    'Assignments',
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
                      color: AppTheme.softSage,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      '08',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    '2nd Year CSE',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Keep track of your academic work',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: const InputDecoration(
                  hintText: 'Search by title or subject...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      count: '08',
                      label: 'Total\nassignments',
                      backgroundColor: AppTheme.surface,
                      hasBorder: true,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      count: '04',
                      label: 'Upcoming',
                      backgroundColor: Color(0xFFE3EDE5),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      count: '02',
                      label: 'Overdue',
                      backgroundColor: Color(0xFFFCEAEA),
                      countColor: Color(0xFF991B1B),
                      labelColor: Color(0xFF991B1B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: _statuses.map((status) {
                  final selected = status == _selectedStatus;
                  return ChoiceChip(
                    label: Text(status),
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
                    onSelected: (_) => setState(() => _selectedStatus = status),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _subjects.map((subject) {
                    final selected = subject == _selectedSubject;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(subject),
                        selected: selected,
                        selectedColor: AppTheme.softSage,
                        backgroundColor: AppTheme.surface,
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                        shape: const StadiumBorder(
                          side: BorderSide(color: AppTheme.border),
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedSubject = subject),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'All coursework',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Showing ${filtered.length} items',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...filtered.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _AssignmentCard(
                    item: item,
                    onTap: () =>
                        context.push(AppConstants.assignmentDetailsRoute),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.count,
    required this.label,
    required this.backgroundColor,
    this.hasBorder = false,
    this.countColor = AppTheme.textPrimary,
    this.labelColor = AppTheme.textSecondary,
  });

  final String count;
  final String label;
  final Color backgroundColor;
  final bool hasBorder;
  final Color countColor;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 108,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: hasBorder ? Border.all(color: AppTheme.border) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: countColor,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _AssignmentItem {
  const _AssignmentItem({
    required this.subject,
    required this.status,
    required this.title,
    required this.assigned,
    required this.deadline,
    required this.footer,
    required this.isOverdue,
  });

  final String subject;
  final String status;
  final String title;
  final String assigned;
  final String deadline;
  final String footer;
  final bool isOverdue;
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.item, required this.onTap});

  final _AssignmentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.softSage,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      item.subject,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: item.isOverdue
                          ? const Color(0xFFFCEAEA)
                          : const Color(0xFFFDF3E7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      item.status,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: item.isOverdue
                            ? const Color(0xFF991B1B)
                            : const Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.assigned,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: item.isOverdue
                        ? const Color(0xFF991B1B)
                        : AppTheme.textPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.deadline,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: item.isOverdue
                          ? const Color(0xFF991B1B)
                          : AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.footer,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

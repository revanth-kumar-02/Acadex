import 'dart:typed_data';

import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/utils/validators.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:acadex/features/home/viewmodel/home_view_model.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PostAnnouncementScreen extends ConsumerStatefulWidget {
  const PostAnnouncementScreen({super.key});

  @override
  ConsumerState<PostAnnouncementScreen> createState() =>
      _PostAnnouncementScreenState();
}

class _PostAnnouncementScreenState
    extends ConsumerState<PostAnnouncementScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  DateTime? _eventDate;
  Uint8List? _attachmentBytes;
  String? _attachmentName;

  static const _types = [
    'General Notice',
    'Schedule Change',
    'Training Session',
    'Room Change',
    'Important Update',
  ];
  String _selectedType = 'General Notice';
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: Validators.allowedAssignmentExtensions.toList(),
    );
    if (files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    final err = Validators.validateFile(
      fileName: file.name,
      sizeBytes: bytes.length,
      allowedExtensions: Validators.allowedAssignmentExtensions,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _attachmentBytes = bytes;
      _attachmentName = file.name;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final titleErr = Validators.requiredField(
      _titleController.text,
      'Announcement title',
    );
    final descErr = Validators.requiredField(
      _descriptionController.text,
      'Description',
    );
    if (titleErr != null || descErr != null) {
      setState(() => _error = titleErr ?? descErr);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await ref
          .read(announcementsViewModelProvider.notifier)
          .createAnnouncement(
            announcementType: _selectedType,
            title: _titleController.text,
            description: _descriptionController.text,
            eventDate: _eventDate,
            location: _locationController.text,
            attachmentBytes: _attachmentBytes,
            attachmentName: _attachmentName,
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppTheme.border),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.pop(),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(Icons.close_rounded, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Post Announcement',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Share an important update with your class',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEAEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF991B1B),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const Text(
                'Announcement Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _FormSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClassLabeledField(
                      label: 'Announcement Title *',
                      hint: 'Enter announcement title',
                      controller: _titleController,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Announcement Type *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _types.map((type) {
                        final selected = type == _selectedType;
                        return ChoiceChip(
                          label: Text(type),
                          selected: selected,
                          selectedColor: AppTheme.forestDark,
                          backgroundColor: AppTheme.background,
                          labelStyle: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppTheme.textPrimary,
                          ),
                          shape: StadiumBorder(
                            side: BorderSide(
                              color: selected
                                  ? AppTheme.forestDark
                                  : AppTheme.border,
                            ),
                          ),
                          onSelected: (_) {
                            setState(() {
                              _selectedType = type;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Description *',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Write the announcement details here',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Additional Information (Optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _FormSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Event or Effective Date'),
                      subtitle: Text(
                        _eventDate == null
                            ? 'Optional (tap to select)'
                            : '${_eventDate!.day}/${_eventDate!.month}/${_eventDate!.year}',
                      ),
                      trailing: _eventDate == null
                          ? const Icon(Icons.calendar_today_outlined, size: 18)
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () =>
                                  setState(() => _eventDate = null),
                            ),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _eventDate ?? DateTime.now(),
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) {
                          setState(() => _eventDate = picked);
                        }
                      },
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Optional for general notices.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClassLabeledField(
                      label: 'Location',
                      hint: 'e.g. Seminar Hall 2',
                      controller: _locationController,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Attachment (Optional)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _FormSectionCard(
                child: Row(
                  children: [
                    const Icon(Icons.attach_file_rounded),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _attachmentName ?? 'Attach PDF or DOCX (max 10 MB)',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _pickFile,
                      child: Text(
                        _attachmentName == null ? 'Choose File' : 'Change',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.campaign_rounded, size: 18),
                label: const Text('Publish Announcement'),
              ),
              const SizedBox(height: 10),
              const Text(
                'This announcement will be visible to all classmates.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: child,
    );
  }
}

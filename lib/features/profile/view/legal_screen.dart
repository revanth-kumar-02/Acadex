import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/core/widgets/class_components.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum LegalDocumentType { terms, privacy }

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.type});

  final LegalDocumentType type;

  @override
  Widget build(BuildContext context) {
    final isTerms = type == LegalDocumentType.terms;
    final title = isTerms ? 'Terms of Service' : 'Privacy Policy';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  ClassBackButton(onPressed: () => context.pop()),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: isTerms
                        ? const [
                            _LegalSection(
                              heading: '1. Class-Only Access',
                              body: 'Class is restricted exclusively to approved students of the 2nd-year class. Accounts are verified against the class allowlist by college email and roll number.',
                            ),
                            _LegalSection(
                              heading: '2. Academic Content & Ownership',
                              body: 'Students retain ownership of the assignments, study notes, and announcements they publish. You may only edit or delete content that you created.',
                            ),
                            _LegalSection(
                              heading: '3. Acceptable Use',
                              body: 'Share only accurate academic coursework, notes, and class notices. Do not upload malicious files, copyrighted material without permission, or unrelated spam.',
                            ),
                            _LegalSection(
                              heading: '4. Account Suspension',
                              body: 'Class administrators may suspend membership or remove content that violates these terms.',
                            ),
                          ]
                        : const [
                            _LegalSection(
                              heading: '1. Information We Collect',
                              body: 'Class stores your full name, college email, roll number, optional profile avatar, and the academic assignments, notes, and announcements you publish.',
                            ),
                            _LegalSection(
                              heading: '2. How Your Data Is Used',
                              body: 'Your profile and academic posts are shared strictly with approved members of your 2nd-year class and used to deliver real-time class notifications.',
                            ),
                            _LegalSection(
                              heading: '3. Storage & Security',
                              body: 'All data is hosted on Supabase with PostgreSQL Row Level Security (RLS). Notes and assignment attachments are stored in private buckets accessible only via short-lived signed URLs.',
                            ),
                            _LegalSection(
                              heading: '4. Your Controls',
                              body: 'You can update your profile name and avatar, manage notification preferences in Settings, or delete your own uploaded files and posts at any time.',
                            ),
                          ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  const _LegalSection({required this.heading, required this.body});

  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

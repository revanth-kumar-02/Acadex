import 'package:acadex/core/theme/app_theme.dart';
import 'package:acadex/features/assignments/data/class_ai_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showClassAiSheet({
  required BuildContext context,
  required String assignmentId,
  required ClassAiAction action,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ClassAiSheet(assignmentId: assignmentId, action: action),
  );
}

class _ClassAiSheet extends ConsumerStatefulWidget {
  const _ClassAiSheet({required this.assignmentId, required this.action});

  final String assignmentId;
  final ClassAiAction action;

  @override
  ConsumerState<_ClassAiSheet> createState() => _ClassAiSheetState();
}

class _ClassAiSheetState extends ConsumerState<_ClassAiSheet> {
  ClassAiResponse? _response;
  String? _error;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(classAiServiceProvider)
          .generate(assignmentId: widget.assignmentId, action: widget.action);
      if (!mounted) return;
      setState(() {
        _response = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _copy() async {
    final text = _response?.answer;
    if (text == null || text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Answer copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondaryColor = isDark
        ? const Color(0xFF9EABA2)
        : AppTheme.textSecondary;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.action.label,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (_response != null)
                          Text(
                            'Class AI · ${(_response!.latencyMs / 1000).toStringAsFixed(1)}s',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_response != null && !_isLoading) ...[
                    IconButton(
                      tooltip: 'Copy answer',
                      onPressed: _copy,
                      icon: const Icon(Icons.copy_rounded, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Regenerate',
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Generating with Class AI...'),
                          ],
                        ),
                      )
                    : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF991B1B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: _load,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        controller: scrollController,
                        child: _FormattedAiText(
                          text: _response!.answer,
                          isDark: isDark,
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

class _FormattedAiText extends StatelessWidget {
  const _FormattedAiText({required this.text, required this.isDark});

  final String text;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final parts = text.split('```');
    final widgets = <Widget>[];
    for (var i = 0; i < parts.length; i++) {
      final chunk = parts[i];
      if (chunk.trim().isEmpty) continue;
      if (i.isOdd) {
        final lines = chunk.split('\n');
        final code = (lines.length > 1 ? lines.sublist(1) : lines).join('\n');
        widgets.add(
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A221D) : const Color(0xFFF3F6F4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF2D3831) : AppTheme.border,
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                code.trimRight(),
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SelectableText(
              chunk.trim(),
              style: const TextStyle(fontSize: 14, height: 1.55),
            ),
          ),
        );
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: widgets,
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationPrefsState {
  const NotificationPrefsState({
    this.allEnabled = true,
    this.assignmentsEnabled = true,
    this.notesEnabled = true,
    this.announcementsEnabled = true,
  });

  final bool allEnabled;
  final bool assignmentsEnabled;
  final bool notesEnabled;
  final bool announcementsEnabled;

  bool shouldShowLocalAlert(String eventType) {
    if (!allEnabled) return false;
    return switch (eventType) {
      'assignment' => assignmentsEnabled,
      'note' => notesEnabled,
      'announcement' => announcementsEnabled,
      _ => true,
    };
  }

  NotificationPrefsState copyWith({
    bool? allEnabled,
    bool? assignmentsEnabled,
    bool? notesEnabled,
    bool? announcementsEnabled,
  }) {
    return NotificationPrefsState(
      allEnabled: allEnabled ?? this.allEnabled,
      assignmentsEnabled: assignmentsEnabled ?? this.assignmentsEnabled,
      notesEnabled: notesEnabled ?? this.notesEnabled,
      announcementsEnabled: announcementsEnabled ?? this.announcementsEnabled,
    );
  }
}

class NotificationPrefsNotifier extends Notifier<NotificationPrefsState> {
  static const _kAll = 'notif_pref_all';
  static const _kAssign = 'notif_pref_assignments';
  static const _kNotes = 'notif_pref_notes';
  static const _kAnnounce = 'notif_pref_announcements';

  @override
  NotificationPrefsState build() {
    _load();
    return const NotificationPrefsState();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = NotificationPrefsState(
      allEnabled: prefs.getBool(_kAll) ?? true,
      assignmentsEnabled: prefs.getBool(_kAssign) ?? true,
      notesEnabled: prefs.getBool(_kNotes) ?? true,
      announcementsEnabled: prefs.getBool(_kAnnounce) ?? true,
    );
  }

  Future<void> setAll(bool value) async {
    state = state.copyWith(allEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAll, value);
  }

  Future<void> setAssignments(bool value) async {
    state = state.copyWith(assignmentsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAssign, value);
  }

  Future<void> setNotes(bool value) async {
    state = state.copyWith(notesEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kNotes, value);
  }

  Future<void> setAnnouncements(bool value) async {
    state = state.copyWith(announcementsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAnnounce, value);
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsNotifier, NotificationPrefsState>(
      NotificationPrefsNotifier.new,
    );

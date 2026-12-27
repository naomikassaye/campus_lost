import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the ID of a report that is being submitted, so that a retry
/// after an app restart does not create a second report.
class PendingSubmission {
  const PendingSubmission({
    required this.fingerprint,
    required this.id,
    required this.createdAt,
    this.imageUrl,
  });

  /// The form content this submission was created from.
  final String fingerprint;
  final String id;
  final DateTime createdAt;
  final String? imageUrl;
}

abstract interface class PendingSubmissionStore {
  Future<PendingSubmission?> load(String userId);
  Future<void> save(String userId, PendingSubmission submission);
  Future<void> clear(String userId);
}

class InMemoryPendingSubmissionStore implements PendingSubmissionStore {
  final Map<String, PendingSubmission> _entries = {};

  @override
  Future<PendingSubmission?> load(String userId) async => _entries[userId];

  @override
  Future<void> save(String userId, PendingSubmission submission) async {
    _entries[userId] = submission;
  }

  @override
  Future<void> clear(String userId) async {
    _entries.remove(userId);
  }
}

class SharedPreferencesPendingSubmissionStore
    implements PendingSubmissionStore {
  // Not a campus_cache_ key: clearing the cache must not remove it.
  static String _key(String userId) => 'pending_report_$userId';

  @override
  Future<PendingSubmission?> load(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final text = preferences.getString(_key(userId));
    if (text == null) return null;

    final json = jsonDecode(text) as Map<String, dynamic>;
    return PendingSubmission(
      fingerprint: json['fingerprint'] as String,
      id: json['id'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      imageUrl: json['imageUrl'] as String?,
    );
  }

  @override
  Future<void> save(String userId, PendingSubmission submission) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key(userId),
      jsonEncode({
        'fingerprint': submission.fingerprint,
        'id': submission.id,
        'createdAt': submission.createdAt.millisecondsSinceEpoch,
        'imageUrl': submission.imageUrl,
      }),
    );
  }

  @override
  Future<void> clear(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_key(userId));
  }
}

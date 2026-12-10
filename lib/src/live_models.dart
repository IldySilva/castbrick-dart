// Models for the live interactions API: `/live/*`.
//
// All fields that the backend may omit or add later are nullable or have
// safe defaults, so payloads from older/newer API versions still parse.

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) mapper) =>
    (raw as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(mapper)
        .toList();

List<String> _strings(Object? raw) =>
    (raw as List<dynamic>? ?? const []).whereType<String>().toList();

/// Activity types accepted by `live.createActivity(type: ...)`.
abstract final class LiveActivityTypes {
  static const String poll = 'Poll';
  static const String vote = 'Vote';
  static const String wordCloud = 'WordCloud';
  static const String qna = 'QnA';
  static const String quiz = 'Quiz';
}

/// Webhook event names of live interactions. They are never sent per vote.
abstract final class LiveWebhookEvents {
  /// A session went live. Payload: [LiveSessionStartedEvent].
  static const String liveSessionStarted = 'LiveSessionStarted';

  /// A session ended, with a summary of its results. Payload: [LiveSessionEndedEvent].
  static const String liveSessionEnded = 'LiveSessionEnded';

  /// An activity closed, with its final results. Payload: [LiveActivityClosedEvent].
  static const String liveActivityClosed = 'LiveActivityClosed';
}

/// A session as returned by `GET /live/sessions`.
class LiveSessionListItem {
  final String id;
  final String title;
  final String? keyword;

  /// Public code — participants join at `https://castbrick.co/e/{code}`.
  final String code;

  /// `Draft`, `Live` or `Ended`.
  final String status;
  final List<String> channels;
  final int activities;
  final int participants;
  final String createdAt;
  final String? startedAt;
  final String? endedAt;

  LiveSessionListItem({
    required this.id,
    required this.title,
    this.keyword,
    required this.code,
    required this.status,
    this.channels = const [],
    this.activities = 0,
    this.participants = 0,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
  });

  factory LiveSessionListItem.fromJson(Map<String, dynamic> json) =>
      LiveSessionListItem(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        keyword: json['keyword'] as String?,
        code: json['code'] as String? ?? '',
        status: json['status'] as String? ?? '',
        channels: _strings(json['channels']),
        activities: json['activities'] as int? ?? 0,
        participants: json['participants'] as int? ?? 0,
        createdAt: json['createdAt'] as String? ?? '',
        startedAt: json['startedAt'] as String?,
        endedAt: json['endedAt'] as String?,
      );
}

/// An option of a poll, vote or quiz. [key] is A, B, C…
class LiveOption {
  final String id;
  final String key;
  final String label;
  final int order;
  final bool isCorrect;

  LiveOption({
    required this.id,
    required this.key,
    required this.label,
    this.order = 0,
    this.isCorrect = false,
  });

  factory LiveOption.fromJson(Map<String, dynamic> json) => LiveOption(
    id: json['id'] as String,
    key: json['key'] as String? ?? '',
    label: json['label'] as String? ?? '',
    order: json['order'] as int? ?? 0,
    isCorrect: json['isCorrect'] as bool? ?? false,
  );
}

/// An activity of a session.
class LiveActivity {
  final String id;

  /// See [LiveActivityTypes].
  final String type;
  final String title;
  final int order;

  /// `Pending`, `Open` or `Closed`.
  final String status;
  final bool allowMultiple;
  final int maxChoices;
  final bool allowChange;
  final List<String> channels;
  final String? openedAt;
  final String? closedAt;
  final List<LiveOption> options;

  LiveActivity({
    required this.id,
    required this.type,
    required this.title,
    this.order = 0,
    required this.status,
    this.allowMultiple = false,
    this.maxChoices = 1,
    this.allowChange = false,
    this.channels = const [],
    this.openedAt,
    this.closedAt,
    this.options = const [],
  });

  factory LiveActivity.fromJson(Map<String, dynamic> json) => LiveActivity(
    id: json['id'] as String,
    type: json['type'] as String? ?? '',
    title: json['title'] as String? ?? '',
    order: json['order'] as int? ?? 0,
    status: json['status'] as String? ?? '',
    allowMultiple: json['allowMultiple'] as bool? ?? false,
    maxChoices: json['maxChoices'] as int? ?? 1,
    allowChange: json['allowChange'] as bool? ?? false,
    channels: _strings(json['channels']),
    openedAt: json['openedAt'] as String?,
    closedAt: json['closedAt'] as String?,
    options: _list(json['options'], LiveOption.fromJson),
  );
}

/// A session with its activities, as returned by `GET /live/sessions/{id}`.
class LiveSession {
  final String id;
  final String title;
  final String? keyword;
  final String shortCode;

  /// Public code — participants join at `https://castbrick.co/e/{code}`.
  final String code;

  /// Token of the presenter screen `https://castbrick.co/present/{presenterToken}`.
  /// Treat it like a secret.
  final String presenterToken;

  /// `Draft`, `Live` or `Ended`.
  final String status;
  final List<String> channels;
  final String? currentActivityId;
  final bool showResultsToAudience;
  final String createdAt;
  final String? startedAt;
  final String? endedAt;
  final int participants;
  final int responses;
  final List<LiveActivity> activities;

  LiveSession({
    required this.id,
    required this.title,
    this.keyword,
    this.shortCode = '',
    required this.code,
    required this.presenterToken,
    required this.status,
    this.channels = const [],
    this.currentActivityId,
    this.showResultsToAudience = true,
    required this.createdAt,
    this.startedAt,
    this.endedAt,
    this.participants = 0,
    this.responses = 0,
    this.activities = const [],
  });

  factory LiveSession.fromJson(Map<String, dynamic> json) => LiveSession(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    keyword: json['keyword'] as String?,
    shortCode: json['shortCode'] as String? ?? '',
    code: json['code'] as String? ?? '',
    presenterToken: json['presenterToken'] as String? ?? '',
    status: json['status'] as String? ?? '',
    channels: _strings(json['channels']),
    currentActivityId: json['currentActivityId'] as String?,
    showResultsToAudience: json['showResultsToAudience'] as bool? ?? true,
    createdAt: json['createdAt'] as String? ?? '',
    startedAt: json['startedAt'] as String?,
    endedAt: json['endedAt'] as String?,
    participants: json['participants'] as int? ?? 0,
    responses: json['responses'] as int? ?? 0,
    activities: _list(json['activities'], LiveActivity.fromJson),
  );
}

/// An option when creating or updating an activity. [isCorrect] marks the
/// right answer of a quiz.
class LiveOptionInput {
  final String label;
  final bool isCorrect;

  const LiveOptionInput(this.label, {this.isCorrect = false});

  Map<String, dynamic> toJson() => {'label': label, 'isCorrect': isCorrect};
}

/// Count of one option.
class LiveOptionResult {
  final String id;
  final String key;
  final String label;
  final int count;
  final num percent;
  final bool isCorrect;

  LiveOptionResult({
    required this.id,
    required this.key,
    required this.label,
    this.count = 0,
    this.percent = 0,
    this.isCorrect = false,
  });

  factory LiveOptionResult.fromJson(Map<String, dynamic> json) =>
      LiveOptionResult(
        id: json['id'] as String,
        key: json['key'] as String? ?? '',
        label: json['label'] as String? ?? '',
        count: json['count'] as int? ?? 0,
        percent: json['percent'] as num? ?? 0,
        isCorrect: json['isCorrect'] as bool? ?? false,
      );
}

/// A visible word of a word cloud.
class LiveWordResult {
  final String text;
  final int count;

  LiveWordResult({required this.text, this.count = 0});

  factory LiveWordResult.fromJson(Map<String, dynamic> json) => LiveWordResult(
    text: json['text'] as String? ?? '',
    count: json['count'] as int? ?? 0,
  );
}

/// A text answer (Q&A question or word). [id] is the response ID used by
/// `live.approveResponse` / `live.rejectResponse`.
class LiveTextResult {
  final String id;
  final String text;

  /// `Accepted`, `PendingModeration`, `Approved` or `Rejected`.
  final String status;
  final String channel;
  final String createdAt;

  LiveTextResult({
    required this.id,
    required this.text,
    required this.status,
    this.channel = '',
    this.createdAt = '',
  });

  factory LiveTextResult.fromJson(Map<String, dynamic> json) => LiveTextResult(
    id: json['id'] as String,
    text: json['text'] as String? ?? '',
    status: json['status'] as String? ?? '',
    channel: json['channel'] as String? ?? '',
    createdAt: json['createdAt'] as String? ?? '',
  );
}

/// Aggregated results of one activity.
class LiveActivityResults {
  final String id;
  final String type;
  final String title;
  final String status;
  final int participants;
  final int responses;
  final List<LiveOptionResult> options;
  final List<LiveWordResult> words;
  final List<LiveTextResult> texts;

  LiveActivityResults({
    required this.id,
    required this.type,
    required this.title,
    required this.status,
    this.participants = 0,
    this.responses = 0,
    this.options = const [],
    this.words = const [],
    this.texts = const [],
  });

  factory LiveActivityResults.fromJson(Map<String, dynamic> json) =>
      LiveActivityResults(
        id: json['id'] as String,
        type: json['type'] as String? ?? '',
        title: json['title'] as String? ?? '',
        status: json['status'] as String? ?? '',
        participants: json['participants'] as int? ?? 0,
        responses: json['responses'] as int? ?? 0,
        options: _list(json['options'], LiveOptionResult.fromJson),
        words: _list(json['words'], LiveWordResult.fromJson),
        texts: _list(json['texts'], LiveTextResult.fromJson),
      );
}

/// A row of the quiz leaderboard (most correct answers; ties go to the fastest).
class LiveLeaderboardEntry {
  final int rank;
  final String name;
  final int correct;
  final int answered;

  LiveLeaderboardEntry({
    required this.rank,
    required this.name,
    this.correct = 0,
    this.answered = 0,
  });

  factory LiveLeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LiveLeaderboardEntry(
        rank: json['rank'] as int? ?? 0,
        name: json['name'] as String? ?? '',
        correct: json['correct'] as int? ?? 0,
        answered: json['answered'] as int? ?? 0,
      );
}

/// Results of a session, as returned by `GET /live/sessions/{id}/results`.
class LiveSessionResults {
  final String sessionId;
  final String status;
  final String? currentActivityId;
  final int participants;
  final List<LiveActivityResults> activities;

  /// Quiz leaderboard; `null` when the session has no quiz.
  final List<LiveLeaderboardEntry>? leaderboard;

  LiveSessionResults({
    required this.sessionId,
    required this.status,
    this.currentActivityId,
    this.participants = 0,
    this.activities = const [],
    this.leaderboard,
  });

  factory LiveSessionResults.fromJson(Map<String, dynamic> json) =>
      LiveSessionResults(
        sessionId: json['sessionId'] as String? ?? '',
        status: json['status'] as String? ?? '',
        currentActivityId: json['currentActivityId'] as String?,
        participants: json['participants'] as int? ?? 0,
        activities: _list(json['activities'], LiveActivityResults.fromJson),
        leaderboard: json['leaderboard'] == null
            ? null
            : _list(json['leaderboard'], LiveLeaderboardEntry.fromJson),
      );
}

/// Payload of the `LiveSessionStarted` webhook event.
class LiveSessionStartedEvent {
  final String sessionId;
  final String title;
  final String code;
  final String? startedAt;

  LiveSessionStartedEvent({
    required this.sessionId,
    required this.title,
    required this.code,
    this.startedAt,
  });

  factory LiveSessionStartedEvent.fromJson(Map<String, dynamic> json) =>
      LiveSessionStartedEvent(
        sessionId: json['sessionId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        code: json['code'] as String? ?? '',
        startedAt: json['startedAt'] as String?,
      );
}

/// Payload of the `LiveActivityClosed` webhook event.
class LiveActivityClosedEvent {
  final String sessionId;
  final String title;
  final String code;

  /// Final results of the activity that closed.
  final LiveActivityResults? activity;

  LiveActivityClosedEvent({
    required this.sessionId,
    required this.title,
    required this.code,
    this.activity,
  });

  factory LiveActivityClosedEvent.fromJson(Map<String, dynamic> json) =>
      LiveActivityClosedEvent(
        sessionId: json['sessionId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        code: json['code'] as String? ?? '',
        activity: json['activity'] is Map<String, dynamic>
            ? LiveActivityResults.fromJson(
                json['activity'] as Map<String, dynamic>,
              )
            : null,
      );
}

/// Payload of the `LiveSessionEnded` webhook event.
class LiveSessionEndedEvent {
  final String sessionId;
  final String title;
  final String code;
  final String? startedAt;
  final String? endedAt;

  /// Results of every activity (and the quiz leaderboard).
  final LiveSessionResults? results;

  LiveSessionEndedEvent({
    required this.sessionId,
    required this.title,
    required this.code,
    this.startedAt,
    this.endedAt,
    this.results,
  });

  factory LiveSessionEndedEvent.fromJson(Map<String, dynamic> json) =>
      LiveSessionEndedEvent(
        sessionId: json['sessionId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        code: json['code'] as String? ?? '',
        startedAt: json['startedAt'] as String?,
        endedAt: json['endedAt'] as String?,
        results: json['results'] is Map<String, dynamic>
            ? LiveSessionResults.fromJson(
                json['results'] as Map<String, dynamic>,
              )
            : null,
      );
}

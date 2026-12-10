import '../client.dart';
import '../live_models.dart';
import '../models.dart';

/// Live interactions API — polls, votes, word clouds, audience Q&A and quizzes.
///
/// Participants answer on the web at `https://castbrick.co/e/{code}`; the
/// presenter screen is `https://castbrick.co/present/{presenterToken}` (treat
/// the presenter token like a secret). Requires an API key with full
/// permission: SMS-only keys get `403`.
class LiveResource {
  final CastBrickClient _client;

  LiveResource(this._client);

  // ── Sessions ──────────────────────────────────────────────────────────────

  /// Lists sessions, most recent first, optionally filtered by [search].
  Future<PagedResult<LiveSessionListItem>> listSessions({
    int page = 1,
    int pageSize = 20,
    String? search,
  }) async {
    final raw = await _client.get<Map<String, dynamic>>(
      '/live/sessions',
      params: {
        'page': page,
        'pageSize': pageSize,
        if (search != null) 'search': search,
      },
    );
    return PagedResult.fromJson(raw, LiveSessionListItem.fromJson);
  }

  /// Creates a session (status `Draft`). Returns the new session ID.
  ///
  /// [channels] currently only accepts `['Web']` (the default); [keyword] is
  /// reserved for SMS voting, which is not available yet.
  Future<String> createSession({
    required String title,
    String? keyword,
    List<String>? channels,
    bool? showResultsToAudience,
  }) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/live/sessions',
      body: _sessionBody(title, keyword, channels, showResultsToAudience),
    );
    return raw['id'] as String;
  }

  /// Gets a session with its activities, public code and presenter token.
  Future<LiveSession> getSession(String id) async {
    final raw = await _client.get<Map<String, dynamic>>('/live/sessions/$id');
    return LiveSession.fromJson(raw);
  }

  /// Updates a session. [channels] and [showResultsToAudience] keep their
  /// current value when `null`. Ended sessions cannot be changed.
  Future<void> updateSession(
    String id, {
    required String title,
    String? keyword,
    List<String>? channels,
    bool? showResultsToAudience,
  }) async {
    await _client.put<void>(
      '/live/sessions/$id',
      body: _sessionBody(title, keyword, channels, showResultsToAudience),
    );
  }

  /// Deletes a session with all its activities and responses.
  Future<void> deleteSession(String id) {
    return _client.delete('/live/sessions/$id');
  }

  /// Puts the session live (sends `LiveSessionStarted` the first time).
  Future<void> startSession(String id) async {
    await _client.post<void>('/live/sessions/$id/start', body: {});
  }

  /// Ends the session: closes the open activity and sends `LiveSessionEnded`.
  /// Cannot be undone.
  Future<void> endSession(String id) async {
    await _client.post<void>('/live/sessions/$id/end', body: {});
  }

  /// Aggregated results of every activity (and the quiz leaderboard, when
  /// the session has quizzes).
  Future<LiveSessionResults> getResults(String id) async {
    final raw = await _client.get<Map<String, dynamic>>(
      '/live/sessions/$id/results',
    );
    return LiveSessionResults.fromJson(raw);
  }

  // ── Activities ────────────────────────────────────────────────────────────

  /// Adds an activity to a session. Returns the new activity ID.
  ///
  /// [type] is one of [LiveActivityTypes]. Poll, Vote and Quiz need 2–20
  /// [options]; a Quiz needs exactly one option with `isCorrect: true`.
  /// [allowMultiple], [maxChoices] and [allowChange] only apply to polls.
  Future<String> createActivity(
    String sessionId, {
    required String type,
    required String title,
    List<LiveOptionInput>? options,
    bool? allowMultiple,
    int? maxChoices,
    bool? allowChange,
  }) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/live/sessions/$sessionId/activities',
      body: _activityBody(
        type,
        title,
        options,
        allowMultiple,
        maxChoices,
        allowChange,
      ),
    );
    return raw['id'] as String;
  }

  /// Updates an activity. Type and options cannot change once it has
  /// responses. Returns the activity ID.
  Future<String> updateActivity(
    String sessionId,
    String activityId, {
    required String type,
    required String title,
    List<LiveOptionInput>? options,
    bool? allowMultiple,
    int? maxChoices,
    bool? allowChange,
  }) async {
    final raw = await _client.put<Map<String, dynamic>?>(
      '/live/sessions/$sessionId/activities/$activityId',
      body: _activityBody(
        type,
        title,
        options,
        allowMultiple,
        maxChoices,
        allowChange,
      ),
    );
    return raw?['id'] as String? ?? activityId;
  }

  /// Deletes an activity and its responses.
  Future<void> deleteActivity(String activityId) {
    return _client.delete('/live/activities/$activityId');
  }

  /// Opens an activity for answers. Closes the one that was open and puts
  /// the session live.
  Future<void> openActivity(String activityId) async {
    await _client.post<void>('/live/activities/$activityId/open', body: {});
  }

  /// Closes an activity (sends `LiveActivityClosed` with its final results).
  Future<void> closeActivity(String activityId) async {
    await _client.post<void>('/live/activities/$activityId/close', body: {});
  }

  // ── Moderation ────────────────────────────────────────────────────────────

  /// Approves an audience question (or word) so it shows on the presenter
  /// screen.
  Future<void> approveResponse(String responseId) async {
    await _client.post<void>('/live/responses/$responseId/approve', body: {});
  }

  /// Rejects an audience question (or word).
  Future<void> rejectResponse(String responseId) async {
    await _client.post<void>('/live/responses/$responseId/reject', body: {});
  }

  /// Hides (or shows again with `hide: false`) a word in a word cloud.
  /// Returns how many responses were updated.
  Future<int> setWordHidden(
    String activityId,
    String text, {
    bool hide = true,
  }) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/live/activities/$activityId/words',
      body: {'text': text, 'hide': hide},
    );
    return (raw['updated'] as num? ?? 0).toInt();
  }

  static Map<String, dynamic> _sessionBody(
    String title,
    String? keyword,
    List<String>? channels,
    bool? showResultsToAudience,
  ) => {
    'title': title,
    if (keyword != null) 'keyword': keyword,
    if (channels != null) 'channels': channels,
    if (showResultsToAudience != null)
      'showResultsToAudience': showResultsToAudience,
  };

  static Map<String, dynamic> _activityBody(
    String type,
    String title,
    List<LiveOptionInput>? options,
    bool? allowMultiple,
    int? maxChoices,
    bool? allowChange,
  ) => {
    'type': type,
    'title': title,
    if (options != null) 'options': options.map((o) => o.toJson()).toList(),
    if (allowMultiple != null) 'allowMultiple': allowMultiple,
    if (maxChoices != null) 'maxChoices': maxChoices,
    if (allowChange != null) 'allowChange': allowChange,
  };
}

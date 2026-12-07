import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../client.dart';
import '../partner_models.dart';

/// Partner (reseller) API — manage your end clients, their limits,
/// allocated SMS, API keys, senders, portal links and monthly statements.
///
/// Requires a partner account. With an API key, the key must be a `Full`,
/// non-sandbox key that is **not** linked to a client; otherwise the API
/// returns `403 Partner.ApiKeyNotAllowed`.
class PartnerResource {
  final CastBrickClient _client;

  PartnerResource(this._client);

  /// Lists clients with usage for the period ([from]/[to], default: current
  /// month in Angola time), optionally filtered by [search].
  Future<PartnerClientsReport> listClients({
    DateTime? from,
    DateTime? to,
    String? search,
  }) async {
    final raw = await _client.get<Map<String, dynamic>>(
      '/partner/clients',
      params: {
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
        if (search != null) 'search': search,
      },
    );
    return PartnerClientsReport.fromJson(raw);
  }

  /// Downloads the clients report for the period as an `.xlsx` file.
  Future<Uint8List> exportClients({
    DateTime? from,
    DateTime? to,
    String? search,
  }) {
    return _getBytes('/partner/clients/export', {
      if (from != null) 'from': from.toUtc().toIso8601String(),
      if (to != null) 'to': to.toUtc().toIso8601String(),
      if (search != null) 'search': search,
    });
  }

  /// Gets a client's detail: limit, balance, keys, senders and the last
  /// [months] of billing (default 6).
  Future<PartnerClientDetail> getClient(String id, {int? months}) async {
    final raw = await _client.get<Map<String, dynamic>>(
      '/partner/clients/$id',
      params: {if (months != null) 'months': months},
    );
    return PartnerClientDetail.fromJson(raw);
  }

  /// Creates a client. Returns the new client ID.
  ///
  /// [monthlySmsLimit] `null` means no limit.
  Future<String> createClient({
    required String name,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    String? notes,
    int? monthlySmsLimit,
    num? resalePricePerSms,
    bool? usesAllocation,
    bool? notifyContact,
  }) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/partner/clients',
      body: {
        'name': name,
        'contactName': contactName,
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
        'notes': notes,
        'monthlySmsLimit': monthlySmsLimit,
        if (resalePricePerSms != null) 'resalePricePerSms': resalePricePerSms,
        if (usesAllocation != null) 'usesAllocation': usesAllocation,
        if (notifyContact != null) 'notifyContact': notifyContact,
      },
    );
    return raw['id'] as String;
  }

  /// Updates a client.
  ///
  /// [name], contact fields, [notes] and [monthlySmsLimit] are **replaced**
  /// (passing `null` clears them; `monthlySmsLimit: null` removes the limit).
  /// [resalePricePerSms], [usesAllocation] and [notifyContact] keep their
  /// current value when `null`. Use [clearResalePrice] to remove the price.
  Future<void> updateClient(
    String id, {
    required String name,
    String? contactName,
    String? contactEmail,
    String? contactPhone,
    String? notes,
    int? monthlySmsLimit,
    num? resalePricePerSms,
    bool? usesAllocation,
    bool? notifyContact,
    bool clearResalePrice = false,
  }) async {
    await _client.put<void>(
      '/partner/clients/$id',
      body: {
        'name': name,
        'contactName': contactName,
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
        'notes': notes,
        'monthlySmsLimit': monthlySmsLimit,
        if (resalePricePerSms != null) 'resalePricePerSms': resalePricePerSms,
        if (usesAllocation != null) 'usesAllocation': usesAllocation,
        if (notifyContact != null) 'notifyContact': notifyContact,
        if (clearResalePrice) 'clearResalePrice': true,
      },
    );
  }

  /// Deletes a client. Its keys and senders stay in the account, unlinked.
  Future<void> deleteClient(String id) {
    return _client.delete('/partner/clients/$id');
  }

  /// Pauses all sends for the client, without revoking its keys.
  Future<void> suspendClient(String id, {String? reason}) async {
    await _client.post<void>(
      '/partner/clients/$id/suspend',
      body: {if (reason != null) 'reason': reason},
    );
  }

  /// Resumes sends for a suspended client.
  Future<void> resumeClient(String id) async {
    await _client.post<void>('/partner/clients/$id/resume', body: {});
  }

  /// Gives (positive [amount]) or removes (negative) allocated SMS.
  /// Returns the new allocation balance.
  Future<int> allocate(String id, {required int amount, String? note}) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/partner/clients/$id/allocations',
      body: {'amount': amount, if (note != null) 'note': note},
    );
    return (raw['balance'] as num).toInt();
  }

  /// Creates an SMS-only API key linked to the client.
  /// The full key is only returned in this response.
  Future<PartnerClientKeyCreated> createClientKey(
    String id, {
    String? name,
  }) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/partner/clients/$id/keys',
      body: {if (name != null) 'name': name},
    );
    return PartnerClientKeyCreated.fromJson(raw);
  }

  /// Revokes an API key of the client.
  Future<void> revokeClientKey(String id, String keyId) {
    return _client.delete('/partner/clients/$id/keys/$keyId');
  }

  /// Creates (or renews) the client's read-only portal link and returns its
  /// token. The previous link stops working. The portal is served at
  /// `GET /public/partner-portal/{token}`.
  Future<String> enablePortal(String id) async {
    final raw = await _client.post<Map<String, dynamic>>(
      '/partner/clients/$id/portal',
    );
    return raw['token'] as String;
  }

  /// Disables the client's portal link.
  Future<void> disablePortal(String id) {
    return _client.delete('/partner/clients/$id/portal');
  }

  /// Gets the client's monthly statement. [period] is `yyyy-MM`
  /// (default: current month).
  Future<PartnerClientStatement> getStatement(
    String id, {
    String? period,
  }) async {
    final raw = await _client.get<Map<String, dynamic>>(
      '/partner/clients/$id/statement',
      params: {if (period != null) 'period': period, 'format': 'json'},
    );
    return PartnerClientStatement.fromJson(raw);
  }

  /// Downloads the client's monthly statement as a file.
  /// [format] is `"xlsx"` (default) or `"html"` (printable, partner-branded).
  Future<Uint8List> downloadStatement(
    String id, {
    String? period,
    String format = 'xlsx',
  }) {
    return _getBytes('/partner/clients/$id/statement', {
      if (period != null) 'period': period,
      'format': format,
    });
  }

  /// Imports clients from a CSV file (max 2 MB).
  ///
  /// The header must contain `name` (or `nome`); optional columns:
  /// `contactName`, `email`, `phone`/`telefone`, `limit`/`limite`,
  /// `notes`/`notas`. Separator `,` or `;`.
  Future<PartnerClientImportResult> importClients(
    List<int> csvBytes, {
    String filename = 'clients.csv',
  }) async {
    final request = http.MultipartRequest(
      'POST',
      _uri('/partner/clients/import'),
    )
      ..headers.addAll({
        'Authorization': 'Bearer ${_client.apiKey}',
        'Accept': 'application/json',
      })
      ..files.add(
        http.MultipartFile.fromBytes('file', csvBytes, filename: filename),
      );
    final response = await http.Response.fromStream(
      await _client.httpClient.send(request),
    );
    _ensureSuccess(response);
    return PartnerClientImportResult.fromJson(
      json.decode(response.body) as Map<String, dynamic>,
    );
  }

  /// Links an API key to a client, or unlinks it when [clientId] is `null`.
  Future<void> assignKey(String keyId, String? clientId) async {
    await _client.put<void>(
      '/partner/keys/$keyId/client',
      body: {'clientId': clientId},
    );
  }

  /// Links a sender to a client, or unlinks it when [clientId] is `null`.
  Future<void> assignSender(String senderId, String? clientId) async {
    await _client.put<void>(
      '/partner/senders/$senderId/client',
      body: {'clientId': clientId},
    );
  }

  // ── helpers ─────────────────────────────────────────────────────────

  Uri _uri(String path, [Map<String, String>? params]) {
    var base = _client.baseUrl;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    final uri = Uri.parse('$base$path');
    return params == null || params.isEmpty
        ? uri
        : uri.replace(queryParameters: params);
  }

  Future<Uint8List> _getBytes(String path, Map<String, String> params) async {
    final response = await _client.httpClient.get(
      _uri(path, params),
      headers: {'Authorization': 'Bearer ${_client.apiKey}'},
    );
    _ensureSuccess(response);
    return response.bodyBytes;
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw CastBrickApiError(
      response.statusCode,
      response.body.isNotEmpty ? response.body : response.reasonPhrase ?? '',
    );
  }
}

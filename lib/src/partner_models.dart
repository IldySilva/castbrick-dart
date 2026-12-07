// Models for the partner (reseller) API: `/partner/*`.
//
// All fields that the backend may omit or add later are nullable or have
// safe defaults, so payloads from older/newer API versions still parse.

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) mapper) =>
    (raw as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(mapper)
        .toList();

/// A client of a partner account, as returned by `GET /partner/clients`.
class PartnerClient {
  final String id;
  final String name;
  final String? contactName;
  final String? contactEmail;
  final String? contactPhone;
  final String createdAt;

  /// Monthly SMS limit. `null` means no limit.
  final int? monthlySmsLimit;
  final int usedThisMonth;
  final int sent;
  final int delivered;
  final int failed;
  final num cost;
  final int keys;
  final int senders;
  final String? lastSentAt;
  final int verificationsSent;

  /// Set when the client is suspended (all sends paused).
  final String? suspendedAt;
  final bool usesAllocation;
  final int? allocationBalance;
  final num? resalePricePerSms;

  PartnerClient({
    required this.id,
    required this.name,
    this.contactName,
    this.contactEmail,
    this.contactPhone,
    required this.createdAt,
    this.monthlySmsLimit,
    this.usedThisMonth = 0,
    this.sent = 0,
    this.delivered = 0,
    this.failed = 0,
    this.cost = 0,
    this.keys = 0,
    this.senders = 0,
    this.lastSentAt,
    this.verificationsSent = 0,
    this.suspendedAt,
    this.usesAllocation = false,
    this.allocationBalance,
    this.resalePricePerSms,
  });

  /// Whether the client is currently suspended.
  bool get isSuspended => suspendedAt != null;

  factory PartnerClient.fromJson(Map<String, dynamic> json) => PartnerClient(
    id: json['id'] as String,
    name: json['name'] as String,
    contactName: json['contactName'] as String?,
    contactEmail: json['contactEmail'] as String?,
    contactPhone: json['contactPhone'] as String?,
    createdAt: json['createdAt'] as String? ?? '',
    monthlySmsLimit: json['monthlySmsLimit'] as int?,
    usedThisMonth: json['usedThisMonth'] as int? ?? 0,
    sent: json['sent'] as int? ?? 0,
    delivered: json['delivered'] as int? ?? 0,
    failed: json['failed'] as int? ?? 0,
    cost: json['cost'] as num? ?? 0,
    keys: json['keys'] as int? ?? 0,
    senders: json['senders'] as int? ?? 0,
    lastSentAt: json['lastSentAt'] as String?,
    verificationsSent: json['verificationsSent'] as int? ?? 0,
    suspendedAt: json['suspendedAt'] as String?,
    usesAllocation: json['usesAllocation'] as bool? ?? false,
    allocationBalance: json['allocationBalance'] as int?,
    resalePricePerSms: json['resalePricePerSms'] as num?,
  );
}

/// Totals of a [PartnerClientsReport].
class PartnerClientsTotals {
  final int clients;
  final int sent;
  final int delivered;
  final int failed;
  final num cost;
  final int atLimit;

  PartnerClientsTotals({
    this.clients = 0,
    this.sent = 0,
    this.delivered = 0,
    this.failed = 0,
    this.cost = 0,
    this.atLimit = 0,
  });

  factory PartnerClientsTotals.fromJson(Map<String, dynamic> json) =>
      PartnerClientsTotals(
        clients: json['clients'] as int? ?? 0,
        sent: json['sent'] as int? ?? 0,
        delivered: json['delivered'] as int? ?? 0,
        failed: json['failed'] as int? ?? 0,
        cost: json['cost'] as num? ?? 0,
        atLimit: json['atLimit'] as int? ?? 0,
      );
}

/// Report returned by `GET /partner/clients`.
class PartnerClientsReport {
  final String from;
  final String to;
  final PartnerClientsTotals totals;
  final List<PartnerClient> items;

  PartnerClientsReport({
    required this.from,
    required this.to,
    required this.totals,
    required this.items,
  });

  factory PartnerClientsReport.fromJson(Map<String, dynamic> json) =>
      PartnerClientsReport(
        from: json['from'] as String? ?? '',
        to: json['to'] as String? ?? '',
        totals: PartnerClientsTotals.fromJson(
          json['totals'] as Map<String, dynamic>? ?? const {},
        ),
        items: _list(json['items'], PartnerClient.fromJson),
      );
}

/// An API key linked to a partner client.
class PartnerClientKey {
  final String id;
  final String name;

  /// Masked key (the full key is only returned once, on creation).
  final String key;
  final String permission;
  final bool isActive;
  final String createdAt;
  final String? lastUsedAt;

  PartnerClientKey({
    required this.id,
    required this.name,
    required this.key,
    required this.permission,
    required this.isActive,
    required this.createdAt,
    this.lastUsedAt,
  });

  factory PartnerClientKey.fromJson(Map<String, dynamic> json) =>
      PartnerClientKey(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        key: json['key'] as String? ?? '',
        permission: json['permission'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? false,
        createdAt: json['createdAt'] as String? ?? '',
        lastUsedAt: json['lastUsedAt'] as String?,
      );
}

/// A sender ID linked to a partner client.
class PartnerClientSender {
  final String id;
  final String senderId;
  final String status;
  final bool isDefault;

  PartnerClientSender({
    required this.id,
    required this.senderId,
    required this.status,
    this.isDefault = false,
  });

  factory PartnerClientSender.fromJson(Map<String, dynamic> json) =>
      PartnerClientSender(
        id: json['id'] as String,
        senderId: json['senderId'] as String? ?? '',
        status: json['status'] as String? ?? '',
        isDefault: json['isDefault'] as bool? ?? false,
      );
}

/// Monthly usage/billing line of a partner client.
class PartnerClientMonth {
  /// Period in `yyyy-MM` format.
  final String period;
  final int sent;
  final int delivered;
  final int failed;
  final num cost;

  /// Partner cost (post-paid only). `null` on prepaid accounts.
  final num? amountKz;
  final int verificationsSent;
  final num? resaleAmountKz;
  final num? marginKz;

  PartnerClientMonth({
    required this.period,
    this.sent = 0,
    this.delivered = 0,
    this.failed = 0,
    this.cost = 0,
    this.amountKz,
    this.verificationsSent = 0,
    this.resaleAmountKz,
    this.marginKz,
  });

  factory PartnerClientMonth.fromJson(Map<String, dynamic> json) =>
      PartnerClientMonth(
        period: json['period'] as String? ?? '',
        sent: json['sent'] as int? ?? 0,
        delivered: json['delivered'] as int? ?? 0,
        failed: json['failed'] as int? ?? 0,
        cost: json['cost'] as num? ?? 0,
        amountKz: json['amountKz'] as num?,
        verificationsSent: json['verificationsSent'] as int? ?? 0,
        resaleAmountKz: json['resaleAmountKz'] as num?,
        marginKz: json['marginKz'] as num?,
      );
}

/// An SMS allocation movement (positive gives, negative removes).
class PartnerClientAllocation {
  final String id;
  final int amount;
  final String? note;
  final String createdAt;

  PartnerClientAllocation({
    required this.id,
    required this.amount,
    this.note,
    required this.createdAt,
  });

  factory PartnerClientAllocation.fromJson(Map<String, dynamic> json) =>
      PartnerClientAllocation(
        id: json['id'] as String,
        amount: json['amount'] as int? ?? 0,
        note: json['note'] as String?,
        createdAt: json['createdAt'] as String? ?? '',
      );
}

/// Detail returned by `GET /partner/clients/{id}`.
class PartnerClientDetail {
  final String id;
  final String name;
  final String? contactName;
  final String? contactEmail;
  final String? contactPhone;
  final String? notes;
  final String createdAt;
  final int? monthlySmsLimit;
  final int usedThisMonth;
  final String? lastSentAt;

  /// Company price per SMS (post-paid). `null` on prepaid accounts.
  final num? unitPriceKz;
  final List<PartnerClientKey> keys;
  final List<PartnerClientSender> senders;
  final List<PartnerClientMonth> months;
  final String? suspendedAt;
  final String? suspendedReason;
  final num? resalePricePerSms;
  final bool usesAllocation;
  final int? allocatedTotal;
  final int? allocationBalance;
  final List<PartnerClientAllocation> allocations;
  final bool notifyContact;

  /// Token of the read-only client portal, when enabled.
  final String? portalToken;

  PartnerClientDetail({
    required this.id,
    required this.name,
    this.contactName,
    this.contactEmail,
    this.contactPhone,
    this.notes,
    required this.createdAt,
    this.monthlySmsLimit,
    this.usedThisMonth = 0,
    this.lastSentAt,
    this.unitPriceKz,
    this.keys = const [],
    this.senders = const [],
    this.months = const [],
    this.suspendedAt,
    this.suspendedReason,
    this.resalePricePerSms,
    this.usesAllocation = false,
    this.allocatedTotal,
    this.allocationBalance,
    this.allocations = const [],
    this.notifyContact = false,
    this.portalToken,
  });

  bool get isSuspended => suspendedAt != null;

  factory PartnerClientDetail.fromJson(Map<String, dynamic> json) =>
      PartnerClientDetail(
        id: json['id'] as String,
        name: json['name'] as String,
        contactName: json['contactName'] as String?,
        contactEmail: json['contactEmail'] as String?,
        contactPhone: json['contactPhone'] as String?,
        notes: json['notes'] as String?,
        createdAt: json['createdAt'] as String? ?? '',
        monthlySmsLimit: json['monthlySmsLimit'] as int?,
        usedThisMonth: json['usedThisMonth'] as int? ?? 0,
        lastSentAt: json['lastSentAt'] as String?,
        unitPriceKz: json['unitPriceKz'] as num?,
        keys: _list(json['keys'], PartnerClientKey.fromJson),
        senders: _list(json['senders'], PartnerClientSender.fromJson),
        months: _list(json['months'], PartnerClientMonth.fromJson),
        suspendedAt: json['suspendedAt'] as String?,
        suspendedReason: json['suspendedReason'] as String?,
        resalePricePerSms: json['resalePricePerSms'] as num?,
        usesAllocation: json['usesAllocation'] as bool? ?? false,
        allocatedTotal: json['allocatedTotal'] as int?,
        allocationBalance: json['allocationBalance'] as int?,
        allocations: _list(json['allocations'], PartnerClientAllocation.fromJson),
        notifyContact: json['notifyContact'] as bool? ?? false,
        portalToken: json['portalToken'] as String?,
      );
}

/// A newly created client API key. [key] is only shown once — store it.
class PartnerClientKeyCreated {
  final String id;
  final String name;
  final String key;

  PartnerClientKeyCreated({
    required this.id,
    required this.name,
    required this.key,
  });

  factory PartnerClientKeyCreated.fromJson(Map<String, dynamic> json) =>
      PartnerClientKeyCreated(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        key: json['key'] as String,
      );
}

/// A per-line error from a CSV import.
class PartnerClientImportError {
  final int line;
  final String message;

  PartnerClientImportError({required this.line, required this.message});

  factory PartnerClientImportError.fromJson(Map<String, dynamic> json) =>
      PartnerClientImportError(
        line: json['line'] as int? ?? 0,
        message: json['message'] as String? ?? '',
      );
}

/// Result of `POST /partner/clients/import`.
class PartnerClientImportResult {
  final int created;
  final int skipped;
  final List<PartnerClientImportError> errors;

  PartnerClientImportResult({
    required this.created,
    required this.skipped,
    required this.errors,
  });

  factory PartnerClientImportResult.fromJson(Map<String, dynamic> json) =>
      PartnerClientImportResult(
        created: json['created'] as int? ?? 0,
        skipped: json['skipped'] as int? ?? 0,
        errors: _list(json['errors'], PartnerClientImportError.fromJson),
      );
}

/// A day line of a [PartnerClientStatement].
class PartnerStatementDay {
  final String date;
  final int sms;
  final int verificationsSent;

  PartnerStatementDay({
    required this.date,
    this.sms = 0,
    this.verificationsSent = 0,
  });

  factory PartnerStatementDay.fromJson(Map<String, dynamic> json) =>
      PartnerStatementDay(
        date: json['date'] as String? ?? '',
        sms: json['sms'] as int? ?? 0,
        verificationsSent: json['verificationsSent'] as int? ?? 0,
      );
}

/// A per-sender line of a [PartnerClientStatement].
class PartnerStatementSender {
  final String senderId;
  final int sms;

  PartnerStatementSender({required this.senderId, this.sms = 0});

  factory PartnerStatementSender.fromJson(Map<String, dynamic> json) =>
      PartnerStatementSender(
        senderId: json['senderId'] as String? ?? '',
        sms: json['sms'] as int? ?? 0,
      );
}

/// Monthly statement of a partner client (`format=json`).
class PartnerClientStatement {
  final String partnerName;
  final String? partnerLogoUrl;
  final String clientId;
  final String clientName;
  final String? contactName;
  final String? contactEmail;

  /// Period in `yyyy-MM` format.
  final String period;
  final int sent;
  final int delivered;
  final int failed;
  final int verificationsSent;

  /// SMS that count (sent and not failed + verification sends).
  final int billable;
  final num? resalePricePerSms;
  final num? resaleAmountKz;
  final List<PartnerStatementDay> days;
  final List<PartnerStatementSender> senders;

  PartnerClientStatement({
    required this.partnerName,
    this.partnerLogoUrl,
    required this.clientId,
    required this.clientName,
    this.contactName,
    this.contactEmail,
    required this.period,
    this.sent = 0,
    this.delivered = 0,
    this.failed = 0,
    this.verificationsSent = 0,
    this.billable = 0,
    this.resalePricePerSms,
    this.resaleAmountKz,
    this.days = const [],
    this.senders = const [],
  });

  factory PartnerClientStatement.fromJson(Map<String, dynamic> json) =>
      PartnerClientStatement(
        partnerName: json['partnerName'] as String? ?? '',
        partnerLogoUrl: json['partnerLogoUrl'] as String?,
        clientId: json['clientId'] as String,
        clientName: json['clientName'] as String? ?? '',
        contactName: json['contactName'] as String?,
        contactEmail: json['contactEmail'] as String?,
        period: json['period'] as String? ?? '',
        sent: json['sent'] as int? ?? 0,
        delivered: json['delivered'] as int? ?? 0,
        failed: json['failed'] as int? ?? 0,
        verificationsSent: json['verificationsSent'] as int? ?? 0,
        billable: json['billable'] as int? ?? 0,
        resalePricePerSms: json['resalePricePerSms'] as num?,
        resaleAmountKz: json['resaleAmountKz'] as num?,
        days: _list(json['days'], PartnerStatementDay.fromJson),
        senders: _list(json['senders'], PartnerStatementSender.fromJson),
      );
}

/// Webhook event type names used by the partner API.
///
/// `Webhook.eventType` stays a plain `String`; these are convenience constants.
abstract final class PartnerWebhookEvents {
  /// A partner client reached its monthly limit or ran out of allocated SMS.
  static const String partnerClientLimitReached = 'PartnerClientLimitReached';
}

/// Payload of the `PartnerClientLimitReached` webhook event.
class PartnerClientLimitReachedEvent {
  final String partnerClientId;
  final String name;

  /// `"monthly_limit"` or `"allocation_exhausted"`.
  final String reason;

  /// Used SMS this month (only for `monthly_limit`).
  final int? used;

  /// Monthly limit (only for `monthly_limit`).
  final int? limit;

  /// Period in `yyyy-MM` format.
  final String period;

  PartnerClientLimitReachedEvent({
    required this.partnerClientId,
    required this.name,
    required this.reason,
    this.used,
    this.limit,
    required this.period,
  });

  bool get isMonthlyLimit => reason == 'monthly_limit';
  bool get isAllocationExhausted => reason == 'allocation_exhausted';

  factory PartnerClientLimitReachedEvent.fromJson(Map<String, dynamic> json) =>
      PartnerClientLimitReachedEvent(
        partnerClientId: json['partnerClientId'] as String,
        name: json['name'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        used: json['used'] as int?,
        limit: json['limit'] as int?,
        period: json['period'] as String? ?? '',
      );
}

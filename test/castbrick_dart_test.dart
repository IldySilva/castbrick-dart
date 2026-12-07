import 'dart:convert';
import 'dart:io';
import 'package:castbrick/castbrick.dart';
import 'package:test/test.dart';

void main() {
  final baseUrl =
      Platform.environment['CASTBRICK_BASE_URL'] ?? 'http://127.0.0.1:8787/v1';
  final apiKey = Platform.environment['CASTBRICK_API_KEY'] ?? 'test_api_key';

  Process? mockProcess;

  setUpAll(() async {
    try {
      final client = HttpClient();
      final cleanBase = baseUrl
          .replaceAll('/v1', '')
          .replaceAll(RegExp(r'/+$'), '');
      final req = await client
          .getUrl(Uri.parse('$cleanBase/health'))
          .timeout(const Duration(milliseconds: 500));
      final res = await req.close();
      client.close();
      if (res.statusCode == 200) return;
    } catch (_) {}

    final script = File(
      '${Directory.current.path}/tools/mock-server/server.js',
    );
    if (script.existsSync()) {
      mockProcess = await Process.start('node', [script.path, '8787']);
      await Future.delayed(const Duration(milliseconds: 500));
    }
  });

  tearDownAll(() {
    mockProcess?.kill();
  });

  group('CastBrick Dart SDK Integration Tests', () {
    late CastBrick cb;

    setUp(() {
      cb = CastBrick(apiKey: apiKey, baseUrl: baseUrl);
    });

    tearDown(() {
      cb.close();
    });

    test('exposes all core resources', () {
      expect(cb.sms, isNotNull);
      expect(cb.contacts, isNotNull);
      expect(cb.broadcasts, isNotNull);
      expect(cb.billing, isNotNull);
      expect(cb.push, isNotNull);
      expect(cb.partner, isNotNull);
    });

    test('sms.send sends SMS and returns queued status', () async {
      final res = await cb.sms.send(
        to: ['+244923000000'],
        content: 'Test SMS from Dart SDK',
      );
      expect(res.messageId, isNotEmpty);
      expect(res.status, equals('Queued'));
      expect(res.recipientCount, equals(1));
    });

    test('sms.list returns paginated messages', () async {
      final res = await cb.sms.list(page: 1, pageSize: 10);
      expect(res.items, isNotEmpty);
      expect(res.totalCount, greaterThanOrEqualTo(1));
    });

    test('contacts.list returns contacts list', () async {
      final res = await cb.contacts.list(page: 1, pageSize: 10);
      expect(res.items, isA<List>());
    });

    test('broadcasts.list returns campaigns', () async {
      final res = await cb.broadcasts.list(page: 1, pageSize: 10);
      expect(res.items, isA<List>());
    });

    test('billing.getBalance returns current balance', () async {
      final res = await cb.billing.getBalance();
      expect(res.balance, equals(50000.0));
      expect(res.lowBalanceThreshold, equals(500.0));
    });

    test('throws CastBrickApiError on 401 Unauthorized', () async {
      final badClient = CastBrick(apiKey: 'invalid_key', baseUrl: baseUrl);
      expect(
        () => badClient.sms.send(to: ['+244923000000'], content: 'fail'),
        throwsA(
          isA<CastBrickApiError>().having((e) => e.status, 'status', 401),
        ),
      );
      badClient.close();
    });
  });
  group('Partner resource', () {
    late CastBrick cb;
    const clientId = 'e0000000-0000-0000-0000-000000000001';

    setUp(() {
      cb = CastBrick(apiKey: apiKey, baseUrl: baseUrl);
    });

    tearDown(() {
      cb.close();
    });

    test('partner.listClients returns report with totals', () async {
      final res = await cb.partner.listClients(search: 'Loja');
      expect(res.totals.clients, equals(1));
      expect(res.items, hasLength(1));
      expect(res.items.first.name, equals('Loja Kilamba'));
      expect(res.items.first.monthlySmsLimit, equals(1000));
      expect(res.items.first.allocationBalance, equals(500));
      expect(res.items.first.isSuspended, isFalse);
    });

    test('partner.getClient returns detail with keys/senders/months', () async {
      final res = await cb.partner.getClient(clientId, months: 3);
      expect(res.id, equals(clientId));
      expect(res.keys.single.permission, equals('SmsOnly'));
      expect(res.senders.single.senderId, equals('KILAMBA'));
      expect(res.months.single.period, equals('2026-12'));
      expect(res.allocations.single.amount, equals(600));
    });

    test('partner.createClient returns new id', () async {
      final id = await cb.partner.createClient(
        name: 'Loja Kilamba',
        monthlySmsLimit: 1000,
        resalePricePerSms: 12.5,
      );
      expect(id, equals(clientId));
    });

    test('partner update/delete/suspend/resume complete', () async {
      await cb.partner.updateClient(clientId, name: 'Loja', clearResalePrice: true);
      await cb.partner.suspendClient(clientId, reason: 'Pagamento em atraso');
      await cb.partner.resumeClient(clientId);
      await cb.partner.deleteClient(clientId);
    });

    test('partner.allocate returns new balance', () async {
      final balance = await cb.partner.allocate(clientId, amount: 100, note: 'Top-up');
      expect(balance, equals(600));
    });

    test('partner client keys create/revoke', () async {
      final key = await cb.partner.createClientKey(clientId, name: 'POS');
      expect(key.key, isNotEmpty);
      expect(key.name, equals('POS'));
      await cb.partner.revokeClientKey(clientId, key.id);
    });

    test('partner portal enable/disable', () async {
      final token = await cb.partner.enablePortal(clientId);
      expect(token, equals('portal_mock_token'));
      await cb.partner.disablePortal(clientId);
    });

    test('partner.getStatement returns json statement', () async {
      final s = await cb.partner.getStatement(clientId, period: '2026-11');
      expect(s.period, equals('2026-11'));
      expect(s.billable, equals(121));
      expect(s.days.single.sms, equals(120));
      expect(s.senders.single.senderId, equals('KILAMBA'));
    });

    test('partner.downloadStatement returns bytes (xlsx/html)', () async {
      final xlsx = await cb.partner.downloadStatement(clientId);
      expect(xlsx.take(2), equals([0x50, 0x4b]));
      final html = await cb.partner.downloadStatement(clientId, format: 'html');
      expect(utf8.decode(html), contains('<!DOCTYPE html>'));
    });

    test('partner.exportClients returns xlsx bytes', () async {
      final bytes = await cb.partner.exportClients();
      expect(bytes, isNotEmpty);
    });

    test('partner.importClients uploads CSV as multipart', () async {
      final res = await cb.partner.importClients(
        utf8.encode('name;email;limit\nLoja A;a@x.ao;500\nLoja B;;\n'),
      );
      expect(res.created, equals(2));
      expect(res.skipped, equals(1));
      expect(res.errors.single.line, equals(4));
    });

    test('partner.assignKey / assignSender accept null to unlink', () async {
      await cb.partner.assignKey('k1', clientId);
      await cb.partner.assignKey('k1', null);
      await cb.partner.assignSender('s1', clientId);
      await cb.partner.assignSender('s1', null);
    });

    test('partner errors surface as CastBrickApiError', () async {
      final badClient = CastBrick(apiKey: 'invalid_key', baseUrl: baseUrl);
      await expectLater(
        badClient.partner.importClients(utf8.encode('name\nA\n')),
        throwsA(isA<CastBrickApiError>().having((e) => e.status, 'status', 401)),
      );
      await expectLater(
        badClient.partner.downloadStatement(clientId),
        throwsA(isA<CastBrickApiError>().having((e) => e.status, 'status', 401)),
      );
      badClient.close();
    });
  });

  group('Partner models (offline)', () {
    test('SmsMessage parses optional partnerClientId', () {
      final base = {
        'id': '1',
        'recipientPhone': '+244923000000',
        'message': 'hi',
        'status': 'Sent',
        'retryCount': 0,
      };
      expect(SmsMessage.fromJson(base).partnerClientId, isNull);
      expect(
        SmsMessage.fromJson({...base, 'partnerClientId': 'c1'}).partnerClientId,
        equals('c1'),
      );
    });

    test('PartnerClientLimitReachedEvent parses both reasons', () {
      final monthly = PartnerClientLimitReachedEvent.fromJson({
        'partnerClientId': 'c1',
        'name': 'Loja',
        'reason': 'monthly_limit',
        'used': 1000,
        'limit': 1000,
        'period': '2026-12',
      });
      expect(monthly.isMonthlyLimit, isTrue);
      expect(monthly.limit, equals(1000));

      final alloc = PartnerClientLimitReachedEvent.fromJson({
        'partnerClientId': 'c1',
        'name': 'Loja',
        'reason': 'allocation_exhausted',
        'used': null,
        'limit': null,
        'period': '2026-12',
      });
      expect(alloc.isAllocationExhausted, isTrue);
      expect(alloc.used, isNull);
      expect(
        PartnerWebhookEvents.partnerClientLimitReached,
        equals('PartnerClientLimitReached'),
      );
    });
  });
}

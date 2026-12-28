import 'dart:convert';
import 'dart:io';

import 'package:supdesk/supdesk.dart';
import 'package:test/test.dart';

import 'helpers/mock_adapter.dart';

/// Replays `client-cases.json`, the calls every SupDesk client library must
/// make the same way. The file is recorded in the main SupDesk repository
/// (`packages/mock-server`); do not edit it here.
typedef Json = Map<String, dynamic>;

/// Every method, by the name the shared cases use.
Map<String, Function> methodsOf(SupDesk client) => {
      'submissions.list': client.submissions.list,
      'submissions.get': client.submissions.get,
      'submissions.create': client.submissions.create,
      'submissions.update': client.submissions.update,
      'submissions.delete': client.submissions.delete,
      'feedback.list': client.feedback.list,
      'feedback.get': client.feedback.get,
      'feedback.create': client.feedback.create,
      'feedback.update': client.feedback.update,
      'feedback.delete': client.feedback.delete,
      'changelog.list': client.changelog.list,
      'changelog.get': client.changelog.get,
      'changelog.create': client.changelog.create,
      'changelog.update': client.changelog.update,
      'changelog.delete': client.changelog.delete,
      'messages.list': client.messages.list,
      'messages.get': client.messages.get,
      'messages.create': client.messages.create,
      'messages.update': client.messages.update,
      'messages.delete': client.messages.delete,
      'messages.add_message': client.messages.addMessage,
      'messages.claim': client.messages.claim,
      'messages.release': client.messages.release,
      'messages.handoff': client.messages.handoff,
      'messages.list_notes': client.messages.listNotes,
      'messages.add_note': client.messages.addNote,
      'waitlist.list': client.waitlist.list,
      'waitlist.get': client.waitlist.get,
      'waitlist.create': client.waitlist.create,
      'waitlist.update': client.waitlist.update,
      'waitlist.delete': client.waitlist.delete,
      'beta.programs.list': client.beta.programs.list,
      'beta.programs.get': client.beta.programs.get,
      'beta.programs.create': client.beta.programs.create,
      'beta.programs.update': client.beta.programs.update,
      'beta.programs.delete': client.beta.programs.delete,
      'beta.testers.list': client.beta.testers.list,
      'beta.testers.get': client.beta.testers.get,
      'beta.testers.create': client.beta.testers.create,
      'beta.testers.delete': client.beta.testers.delete,
      'articles.list': client.articles.list,
      'articles.search': client.articles.search,
      'articles.get': client.articles.get,
      'articles.create': client.articles.create,
      'articles.update': client.articles.update,
      'articles.delete': client.articles.delete,
      'article_categories.list': client.articleCategories.list,
      'article_categories.get': client.articleCategories.get,
      'article_categories.create': client.articleCategories.create,
      'article_categories.update': client.articleCategories.update,
      'article_categories.delete': client.articleCategories.delete,
      'customers.list': client.customers.list,
      'customers.get': client.customers.get,
      'customers.create': client.customers.create,
      'customers.update': client.customers.update,
      'customers.unlink': client.customers.unlink,
      'customers.delete': client.customers.delete,
      'events.list': client.events.list,
    };

DeviceParams deviceFrom(Json json) => DeviceParams(
      os: json['os'] as String?,
      osVersion: json['osVersion'] as String?,
      model: json['model'] as String?,
      browser: json['browser'] as String?,
      appVersion: json['appVersion'] as String?,
    );

/// Turns a parameter from its JSON form into what the method takes. Types such
/// as [ThreadStatus] are strings at run time, so those pass through.
Object? argument(String name, Object? value) => switch (name) {
      'updated_after' ||
      'feedback_deadline' ||
      'if_match' =>
        DateTime.parse(value! as String),
      'labels' => (value! as List).cast<String>(),
      'device' => deviceFrom(value! as Json),
      _ => value,
    };

Symbol parameter(String name) => Symbol(
      name.replaceAllMapped(
        RegExp('_([a-z])'),
        (match) => match[1]!.toUpperCase(),
      ),
    );

Future<Object?> invoke(SupDesk client, Json testCase) async {
  final options = testCase['options'] as Json;
  final named = <String, Object?>{
    ...testCase['params'] as Json,
    if (options['if_match'] != null) 'if_match': options['if_match'],
  };
  // The one parameter that is positional here.
  final positional = [...testCase['ids'] as List];
  if (testCase['operation'] == 'articles.search') {
    positional.add(named.remove('q'));
  }
  final result = Function.apply(
    methodsOf(client)[testCase['operation']]!,
    positional,
    {
      for (final MapEntry(:key, :value) in named.entries)
        parameter(key): argument(key, value),
      #options: CallOptions(
        idempotencyKey: options['idempotency_key'] as String?,
      ),
    },
  );
  return await (result as Future<Object?>);
}

/// What the models expose, as JSON.
Object? plain(Object? value) => switch (value) {
      Page() => {
          'data': plain(value.data),
          'pagination': plain(value.pagination),
        },
      ThreadHandoff() => {
          'thread': plain(value.thread),
          'note': plain(value.note),
        },
      ThreadNoteList() => {
          'data': plain(value.data),
          'next_cursor': value.nextCursor,
        },
      EventList() => {
          'data': plain(value.data),
          'pagination': {
            'limit': value.limit,
            'has_more': value.hasMore,
            'next_cursor': value.nextCursor,
          },
        },
      ProjectEvent() => {
          'id': value.id,
          'type': value.type.value,
          'resource_type': value.resourceType,
          'resource_id': value.resourceId,
          'actor_name': value.actorName,
          'data': value.data,
          'created_at': value.createdAt?.toIso8601String(),
        },
      null || String() || num() || bool() => value,
      List() => [for (final item in value) plain(item)],
      Map() => value,
      _ => jsonDecode(jsonEncode((value as dynamic).toJson())),
    };

/// Matches JSON where a time may be spelled differently, and where a null may
/// come back as `''` because the model has a plain string there.
void expectSame(Object? actual, Object? expected, String path) {
  switch (expected) {
    case Map():
      expect(actual, isA<Json>(), reason: path);
      final object = actual! as Json;
      expect(object.keys.toSet(), expected.keys.toSet(), reason: path);
      for (final key in expected.keys) {
        expectSame(object[key], expected[key], '$path.$key');
      }
    case List():
      expect(actual, hasLength(expected.length), reason: path);
      for (final (index, item) in expected.indexed) {
        expectSame((actual! as List)[index], item, '$path[$index]');
      }
    case null:
      expect(actual, anyOf(isNull, ''), reason: path);
    case String() when actual is String && actual != expected:
      final time = DateTime.tryParse(expected);
      expect(time, isNotNull, reason: '$path: $actual is not $expected');
      expect(DateTime.tryParse(actual), time, reason: path);
    default:
      expect(actual, expected, reason: path);
  }
}

void main() {
  final cases =
      jsonDecode(File('test/client-cases.json').readAsStringSync()) as Json;

  group('client cases', () {
    for (final testCase in (cases['calls'] as List).cast<Json>()) {
      test(testCase['name'], () async {
        final responses = (testCase['responses'] as List).cast<Json>();
        final adapter = MockAdapter([
          for (final response in responses)
            MockResponse(
              status: response['status'] as int,
              json: response['body'],
              headers: (response['headers'] as Json).cast<String, String>(),
            ),
        ]);

        Object? result;
        SupDeskApiException? thrown;
        try {
          result = await invoke(clientWith(adapter), testCase);
        } on SupDeskApiException catch (error) {
          thrown = error;
        }

        final request = testCase['request'] as Json;
        final sent = request['headers'] as Json;
        expect(adapter.calls, hasLength(responses.length));
        for (final call in adapter.calls) {
          expect(call.method, request['method']);
          expect(call.uri.path, request['path']);
          expectSame(call.uri.queryParameters, request['query'], 'query');
          expectSame(call.body, request['body'], 'body');
          for (final name in ['idempotency-key', 'if-match']) {
            expectSame(call.header(name), sent[name], name);
          }
        }

        final body = responses.last['body'] as Json?;
        if (testCase['error'] case final Json error) {
          expect(thrown?.statusCode, error['status']);
          expect(thrown?.code, error['code']);
          expect(thrown?.message, error['message']);
          expect(
            [
              for (final detail in thrown!.details)
                {'field': detail.field, 'message': detail.message},
            ],
            error['details'] ?? <Object?>[],
          );
          return;
        }
        expect(thrown, isNull);
        if (body == null) return;
        // Pages and the two lists with their own paging come back whole.
        final isWhole = body.length > 1;
        expectSame(plain(result), isWhole ? body : body['data'], 'result');
      });
    }
  });

  group('webhook cases', () {
    for (final testCase in (cases['webhooks'] as List).cast<Json>()) {
      test(testCase['name'], () {
        final payload = testCase['payload'] as String;
        final headers = (testCase['headers'] as Json).cast<String, String>();
        final secret = testCase['secret'] as String;
        SupDeskWebhookEvent construct() => testCase['version'] == 2
            ? constructEventV2FromHeaders(
                payload: payload,
                headers: headers,
                secret: secret,
                tolerance: Duration(seconds: testCase['tolerance'] as int),
              )
            : constructEventFromHeaders(
                payload: payload,
                headers: headers,
                secret: secret,
              );
        if (testCase['valid'] == true) {
          final expected = jsonDecode(payload) as Json;
          final event = construct();
          expect(event.id, expected['id']);
          expect(event.type.value, expected['event']);
          expect(event.projectId, expected['project_id']);
          expect(event.data, expected['data']);
        } else {
          expect(construct, throwsA(isA<SupDeskException>()));
        }
      });
    }
  });

  // Types such as [ThreadStatus] are strings at run time.
  test('the value lists are the ones the API has', () {
    final values = <String, List<Object?>>{
      'PostStatus': PostStatus.values,
      'SubmissionType': SubmissionType.values,
      'ModerationStatus': ModerationStatus.values,
      'ThreadStatus': ThreadStatus.values,
      'ThreadPriority': ThreadPriority.values,
      'MessageSender': MessageSender.values,
      'EventType': ProjectEventType.values,
      'WaitlistStatus': WaitlistStatus.values,
      'BetaProgramStatus': BetaProgramStatus.values,
      'BetaTesterStatus': BetaTesterStatus.values,
      'ArticleStatus': ArticleStatus.values,
      'ChangelogStatus': ChangelogStatus.values,
      'ChangelogLocale': SupDeskLocale.changelogValues,
      'Locale': SupDeskLocale.values,
    };
    expect(
      values.map((name, list) => MapEntry(name, list.toSet())),
      (cases['values'] as Json)
          .map((name, list) => MapEntry(name, (list as List).toSet())),
    );
  });
}

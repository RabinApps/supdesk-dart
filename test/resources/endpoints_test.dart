import 'package:supdesk/supdesk.dart';
import 'package:test/test.dart';

import '../helpers/mock_adapter.dart';

/// Asserts that one resource method issues exactly the request it documents.
void endpoint(
  String name, {
  required Future<void> Function(SupDesk client) call,
  required String method,
  required String path,
  String query = '',
  Object? body,
  MockResponse? response,
}) {
  test(name, () async {
    final adapter = MockAdapter([
      response ?? MockResponse(json: {'data': <String, Object?>{}}),
    ]);

    await call(clientWith(adapter));

    final request = adapter.calls.single;
    expect(request.method, method, reason: 'method');
    expect(request.uri.path, '/v1$path', reason: 'path');
    expect(request.uri.query, query, reason: 'query');
    expect(request.body, body, reason: 'body');
  });
}

MockResponse get emptyPage => MockResponse(json: pageOf([]));

MockResponse get noContent => const MockResponse(status: 204);

void main() {
  group('submissions', () {
    endpoint(
      'list',
      call: (client) => client.submissions.list(
        status: PostStatus.open,
        type: SubmissionType.bug,
        limit: 10,
        offset: 20,
      ),
      method: 'GET',
      path: '/submissions',
      query: 'status=open&type=bug&limit=10&offset=20',
      response: emptyPage,
    );

    endpoint(
      'list by backlog status',
      call: (client) => client.submissions.list(status: PostStatus.backlog),
      method: 'GET',
      path: '/submissions',
      query: 'status=backlog',
      response: emptyPage,
    );

    endpoint(
      'list without filters',
      call: (client) => client.submissions.list(),
      method: 'GET',
      path: '/submissions',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.submissions.get('sub_1'),
      method: 'GET',
      path: '/submissions/sub_1',
    );

    endpoint(
      'create',
      call: (client) => client.submissions.create(
        type: SubmissionType.feature,
        title: 'Dark mode',
        email: 'user@example.com',
        body: 'Please.',
        name: 'Ada',
        locale: SupDeskLocale.ar,
      ),
      method: 'POST',
      path: '/submissions',
      body: {
        'type': 'feature',
        'title': 'Dark mode',
        'email': 'user@example.com',
        'body': 'Please.',
        'name': 'Ada',
        'locale': 'ar',
      },
    );

    endpoint(
      'create omits unset optional fields',
      call: (client) => client.submissions.create(
        type: SubmissionType.bug,
        title: 'Broken',
        email: 'user@example.com',
      ),
      method: 'POST',
      path: '/submissions',
      body: {
        'type': 'bug',
        'title': 'Broken',
        'email': 'user@example.com',
      },
    );
  });

  group('feedback', () {
    endpoint(
      'list',
      call: (client) => client.feedback.list(status: PostStatus.done, limit: 5),
      method: 'GET',
      path: '/feedback',
      query: 'status=done&limit=5',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.feedback.get('fb_1'),
      method: 'GET',
      path: '/feedback/fb_1',
    );

    endpoint(
      'create',
      call: (client) => client.feedback.create(
        title: 'Love it',
        email: 'user@example.com',
      ),
      method: 'POST',
      path: '/feedback',
      body: {'title': 'Love it', 'email': 'user@example.com'},
    );
  });

  group('changelog', () {
    endpoint(
      'list',
      call: (client) => client.changelog.list(locale: SupDeskLocale.fr),
      method: 'GET',
      path: '/changelog',
      query: 'locale=fr',
      response: emptyPage,
    );

    endpoint(
      'get with locale',
      call: (client) => client.changelog.get('cl_1', locale: SupDeskLocale.ja),
      method: 'GET',
      path: '/changelog/cl_1',
      query: 'locale=ja',
    );

    endpoint(
      'create',
      call: (client) => client.changelog.create(
        title: '1.2.0',
        body: '## Fixes',
        labels: ['Fixed', 'Improved'],
        version: '1.2.0',
        status: ChangelogStatus.published,
        locale: SupDeskLocale.en,
      ),
      method: 'POST',
      path: '/changelog',
      body: {
        'title': '1.2.0',
        'body': '## Fixes',
        'labels': ['Fixed', 'Improved'],
        'version': '1.2.0',
        'status': 'published',
        'locale': 'en',
      },
    );

    endpoint(
      'update',
      call: (client) =>
          client.changelog.update('cl_1', status: ChangelogStatus.draft),
      method: 'PATCH',
      path: '/changelog/cl_1',
      body: {'status': 'draft'},
    );

    endpoint(
      'delete',
      call: (client) => client.changelog.delete('cl_1'),
      method: 'DELETE',
      path: '/changelog/cl_1',
      response: noContent,
    );
  });

  group('messages', () {
    endpoint(
      'list',
      call: (client) => client.messages.list(status: ThreadStatus.open),
      method: 'GET',
      path: '/messages',
      query: 'status=open',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.messages.get('th_1'),
      method: 'GET',
      path: '/messages/th_1',
    );

    endpoint(
      'create',
      call: (client) => client.messages.create(
        email: 'user@example.com',
        name: 'Ada',
        subject: 'Billing',
        body: 'Question about my invoice.',
        locale: SupDeskLocale.es,
      ),
      method: 'POST',
      path: '/messages',
      body: {
        'email': 'user@example.com',
        'name': 'Ada',
        'subject': 'Billing',
        'body': 'Question about my invoice.',
        'locale': 'es',
      },
    );

    endpoint(
      'update',
      call: (client) => client.messages.update(
        'th_1',
        status: ThreadStatus.closed,
        subject: 'Resolved',
      ),
      method: 'PATCH',
      path: '/messages/th_1',
      body: {'status': 'closed', 'subject': 'Resolved'},
    );

    endpoint(
      'delete',
      call: (client) => client.messages.delete('th_1'),
      method: 'DELETE',
      path: '/messages/th_1',
      response: noContent,
    );

    endpoint(
      'addMessage',
      call: (client) => client.messages.addMessage(
        'th_1',
        body: 'On it.',
        sender: MessageSender.member,
      ),
      method: 'POST',
      path: '/messages/th_1/messages',
      body: {'body': 'On it.', 'sender': 'member'},
    );
  });

  group('waitlist', () {
    endpoint(
      'list',
      call: (client) => client.waitlist.list(
        search: 'ada@',
        status: WaitlistStatus.waiting,
      ),
      method: 'GET',
      path: '/waitlist/signups',
      query: 'search=ada%40&status=waiting',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.waitlist.get('wl_1'),
      method: 'GET',
      path: '/waitlist/signups/wl_1',
    );

    endpoint(
      'create',
      call: (client) => client.waitlist.create(
        email: 'ada@example.com',
        referralCode: 'ABC123',
      ),
      method: 'POST',
      path: '/waitlist/signups',
      body: {'email': 'ada@example.com', 'referral_code': 'ABC123'},
    );

    endpoint(
      'update',
      call: (client) =>
          client.waitlist.update('wl_1', status: WaitlistStatus.invited),
      method: 'PATCH',
      path: '/waitlist/signups/wl_1',
      body: {'status': 'invited'},
    );

    endpoint(
      'delete',
      call: (client) => client.waitlist.delete('wl_1'),
      method: 'DELETE',
      path: '/waitlist/signups/wl_1',
      response: noContent,
    );
  });

  group('beta.programs', () {
    endpoint(
      'list',
      call: (client) => client.beta.programs.list(status: 'active'),
      method: 'GET',
      path: '/beta/programs',
      query: 'status=active',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.beta.programs.get('bp_1'),
      method: 'GET',
      path: '/beta/programs/bp_1',
    );

    endpoint(
      'create',
      call: (client) => client.beta.programs.create(
        name: 'Autumn beta',
        version: '2.0.0-beta.1',
        summary: 'New editor',
        accessUrl: 'https://example.test/beta',
        accessInstructions: 'Install TestFlight',
        status: 'active',
        allowPublicSignup: true,
        feedbackDeadline: DateTime.utc(2026, 9, 30),
      ),
      method: 'POST',
      path: '/beta/programs',
      body: {
        'name': 'Autumn beta',
        'version': '2.0.0-beta.1',
        'summary': 'New editor',
        'access_url': 'https://example.test/beta',
        'access_instructions': 'Install TestFlight',
        'status': 'active',
        'allow_public_signup': true,
        'feedback_deadline': '2026-09-30T00:00:00.000Z',
      },
    );

    endpoint(
      'update',
      call: (client) =>
          client.beta.programs.update('bp_1', allowPublicSignup: false),
      method: 'PATCH',
      path: '/beta/programs/bp_1',
      body: {'allow_public_signup': false},
    );

    endpoint(
      'delete',
      call: (client) => client.beta.programs.delete('bp_1'),
      method: 'DELETE',
      path: '/beta/programs/bp_1',
      response: noContent,
    );
  });

  group('beta.testers', () {
    endpoint(
      'list',
      call: (client) =>
          client.beta.testers.list('bp_1', status: 'invited', limit: 50),
      method: 'GET',
      path: '/beta/programs/bp_1/testers',
      query: 'status=invited&limit=50',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.beta.testers.get('bp_1', 'bt_1'),
      method: 'GET',
      path: '/beta/programs/bp_1/testers/bt_1',
    );

    endpoint(
      'create',
      call: (client) =>
          client.beta.testers.create('bp_1', email: 'ada@example.com'),
      method: 'POST',
      path: '/beta/programs/bp_1/testers',
      body: {'email': 'ada@example.com'},
    );

    endpoint(
      'delete',
      call: (client) => client.beta.testers.delete('bp_1', 'bt_1'),
      method: 'DELETE',
      path: '/beta/programs/bp_1/testers/bt_1',
      response: noContent,
    );
  });

  group('articles', () {
    endpoint(
      'list',
      call: (client) => client.articles.list(
        status: ArticleStatus.published,
        categoryId: 'cat_1',
      ),
      method: 'GET',
      path: '/articles',
      query: 'status=published&category_id=cat_1',
      response: emptyPage,
    );

    endpoint(
      'search',
      call: (client) => client.articles.search('how to export', limit: 5),
      method: 'GET',
      path: '/articles/search',
      query: 'q=how+to+export&limit=5',
      response: const MockResponse(json: {'data': <Object?>[]}),
    );

    endpoint(
      'get',
      call: (client) => client.articles.get('art_1'),
      method: 'GET',
      path: '/articles/art_1',
    );

    endpoint(
      'create',
      call: (client) => client.articles.create(
        title: 'How to export',
        body: '# Export',
        excerpt: 'Exporting data',
        slug: 'how-to-export',
        categoryId: 'cat_1',
      ),
      method: 'POST',
      path: '/articles',
      body: {
        'title': 'How to export',
        'body': '# Export',
        'excerpt': 'Exporting data',
        'slug': 'how-to-export',
        'category_id': 'cat_1',
      },
    );

    endpoint(
      'update publishes',
      call: (client) =>
          client.articles.update('art_1', status: ArticleStatus.published),
      method: 'PATCH',
      path: '/articles/art_1',
      body: {'status': 'published'},
    );

    endpoint(
      'delete',
      call: (client) => client.articles.delete('art_1'),
      method: 'DELETE',
      path: '/articles/art_1',
      response: noContent,
    );
  });

  group('articleCategories', () {
    endpoint(
      'list',
      call: (client) => client.articleCategories.list(limit: 25, offset: 25),
      method: 'GET',
      path: '/article-categories',
      query: 'limit=25&offset=25',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.articleCategories.get('cat_1'),
      method: 'GET',
      path: '/article-categories/cat_1',
    );

    endpoint(
      'create',
      call: (client) => client.articleCategories.create(
        name: 'Billing',
        description: 'Invoices and plans',
        sortOrder: 2,
      ),
      method: 'POST',
      path: '/article-categories',
      body: {
        'name': 'Billing',
        'description': 'Invoices and plans',
        'sort_order': 2,
      },
    );

    endpoint(
      'update',
      call: (client) => client.articleCategories.update('cat_1', name: 'Plans'),
      method: 'PATCH',
      path: '/article-categories/cat_1',
      body: {'name': 'Plans'},
    );

    endpoint(
      'delete',
      call: (client) => client.articleCategories.delete('cat_1'),
      method: 'DELETE',
      path: '/article-categories/cat_1',
      response: noContent,
    );
  });

  group('submissions editing', () {
    endpoint(
      'update',
      call: (client) => client.submissions.update(
        'sub_1',
        status: PostStatus.done,
        body: '',
        isPrivate: false,
      ),
      method: 'PATCH',
      path: '/submissions/sub_1',
      body: {'status': 'done', 'body': '', 'is_private': false},
    );

    endpoint(
      'delete',
      call: (client) => client.submissions.delete('sub_1'),
      method: 'DELETE',
      path: '/submissions/sub_1',
      response: noContent,
    );

    endpoint(
      'create with a device',
      call: (client) => client.submissions.create(
        type: SubmissionType.bug,
        title: 'T',
        email: 'a@b.c',
        device: const DeviceParams(os: 'iOS'),
      ),
      method: 'POST',
      path: '/submissions',
      body: {
        'type': 'bug',
        'title': 'T',
        'email': 'a@b.c',
        'device': {'os': 'iOS'},
      },
    );
  });

  group('feedback editing', () {
    endpoint(
      'update',
      call: (client) => client.feedback.update(
        'fb_1',
        status: PostStatus.done,
        body: '',
        isPrivate: false,
      ),
      method: 'PATCH',
      path: '/feedback/fb_1',
      body: {'status': 'done', 'body': '', 'is_private': false},
    );

    endpoint(
      'delete',
      call: (client) => client.feedback.delete('fb_1'),
      method: 'DELETE',
      path: '/feedback/fb_1',
      response: noContent,
    );

    endpoint(
      'create with a device',
      call: (client) => client.feedback.create(
        title: 'T',
        email: 'a@b.c',
        device: const DeviceParams(os: 'iOS'),
      ),
      method: 'POST',
      path: '/feedback',
      body: {
        'title': 'T',
        'email': 'a@b.c',
        'device': {'os': 'iOS'},
      },
    );
  });

  group('working a queue', () {
    endpoint(
      'list filters',
      call: (client) => client.messages.list(
        priority: ThreadPriority.high,
        claimed: false,
        externalId: 'crm-42',
        updatedAfter: DateTime.utc(2026, 7),
        sort: ThreadSort.updatedAt,
        order: SortOrder.ascending,
      ),
      method: 'GET',
      path: '/messages',
      query:
          'priority=high&claimed=false&external_id=crm-42&updated_after=2026-07-01T00%3A00%3A00.000Z&sort=updated_at&order=asc',
      response: emptyPage,
    );

    endpoint(
      'create for a customer',
      call: (client) => client.messages.create(
        email: 'a@b.c',
        body: 'Help',
        sender: MessageSender.endUser,
        priority: ThreadPriority.urgent,
        externalId: 'crm-42',
        notify: false,
      ),
      method: 'POST',
      path: '/messages',
      body: {
        'email': 'a@b.c',
        'body': 'Help',
        'sender': 'end_user',
        'priority': 'urgent',
        'external_id': 'crm-42',
        'notify': false,
      },
    );

    endpoint(
      'update',
      call: (client) => client.messages.update(
        'th_1',
        status: ThreadStatus.wontFix,
        priority: ThreadPriority.low,
      ),
      method: 'PATCH',
      path: '/messages/th_1',
      body: {'status': 'wont_fix', 'priority': 'low'},
    );

    endpoint(
      'add a message without notifying',
      call: (client) => client.messages.addMessage(
        'th_1',
        body: 'On it',
        notify: false,
      ),
      method: 'POST',
      path: '/messages/th_1/messages',
      body: {'body': 'On it', 'notify': false},
    );

    endpoint(
      'claim',
      call: (client) => client.messages.claim('th_1'),
      method: 'POST',
      path: '/messages/th_1/claim',
      body: <String, Object?>{},
    );

    endpoint(
      'release by force',
      call: (client) => client.messages.release('th_1', force: true),
      method: 'POST',
      path: '/messages/th_1/release',
      body: {'force': true},
    );

    endpoint(
      'handoff',
      call: (client) => client.messages.handoff(
        'th_1',
        note: 'Charged twice',
        to: 'billing',
      ),
      method: 'POST',
      path: '/messages/th_1/handoff',
      body: {'note': 'Charged twice', 'to': 'billing'},
    );

    endpoint(
      'list notes',
      call: (client) => client.messages.listNotes(
        'th_1',
        limit: 200,
        cursor: 'abc',
      ),
      method: 'GET',
      path: '/messages/th_1/notes',
      query: 'limit=200&cursor=abc',
      response: emptyPage,
    );

    endpoint(
      'add a note',
      call: (client) => client.messages.addNote('th_1', body: 'Checked'),
      method: 'POST',
      path: '/messages/th_1/notes',
      body: {'body': 'Checked'},
    );
  });

  group('customers', () {
    endpoint(
      'list',
      call: (client) => client.customers.list(q: 'jamie', limit: 5),
      method: 'GET',
      path: '/customers',
      query: 'q=jamie&limit=5',
      response: emptyPage,
    );

    endpoint(
      'get',
      call: (client) => client.customers.get('cus_1'),
      method: 'GET',
      path: '/customers/cus_1',
    );

    endpoint(
      'create',
      call: (client) => client.customers.create(email: 'a@b.c', name: 'Jamie'),
      method: 'POST',
      path: '/customers',
      body: {'email': 'a@b.c', 'name': 'Jamie'},
    );

    endpoint(
      'link',
      call: (client) =>
          client.customers.update('cus_1', primaryCustomerId: 'cus_2'),
      method: 'PATCH',
      path: '/customers/cus_1',
      body: {'primary_customer_id': 'cus_2'},
    );

    endpoint(
      'unlink',
      call: (client) => client.customers.unlink('cus_1'),
      method: 'PATCH',
      path: '/customers/cus_1',
      body: {'primary_customer_id': null},
    );

    endpoint(
      'delete',
      call: (client) => client.customers.delete('cus_1'),
      method: 'DELETE',
      path: '/customers/cus_1',
      response: noContent,
    );
  });

  group('events', () {
    endpoint(
      'list',
      call: (client) => client.events.list(
        after: 1280,
        type: ProjectEventType.threadReopened,
        limit: 100,
      ),
      method: 'GET',
      path: '/events',
      query: 'after=1280&type=thread.reopened&limit=100',
      response: emptyPage,
    );
  });

  group('ids are escaped', () {
    endpoint(
      'a hostile id cannot rewrite the route',
      call: (client) => client.articles.get('../../admin'),
      method: 'GET',
      path: '/articles/..%2F..%2Fadmin',
    );
  });

  group('call options', () {
    test('apply per-call headers and timeout', () async {
      final adapter = MockAdapter([
        MockResponse(json: {'data': <String, Object?>{}}),
      ]);

      await clientWith(adapter).articles.get(
            'art_1',
            options: const CallOptions(
              headers: {'X-Trace': 'abc'},
              timeout: Duration(seconds: 5),
            ),
          );

      expect(adapter.calls.single.header('x-trace'), 'abc');
    });

    test('send ifMatch as a header, keeping the others', () async {
      final adapter = MockAdapter([
        MockResponse(json: {'data': <String, Object?>{}}),
      ]);

      await clientWith(adapter).messages.update(
            'th_1',
            status: ThreadStatus.closed,
            ifMatch: DateTime.parse('2026-03-01T10:00:00.123456+00:00'),
            options: const CallOptions(headers: {'X-Trace': 'abc'}),
          );

      final request = adapter.calls.single;
      // Microseconds matter: the API compares the value exactly.
      expect(request.header('if-match'), '2026-03-01T10:00:00.123456Z');
      expect(request.header('x-trace'), 'abc');
    });

    test('carry an idempotency key', () async {
      final adapter = MockAdapter([
        MockResponse(json: {'data': <String, Object?>{}}),
      ]);

      await clientWith(adapter).customers.create(
            email: 'a@b.c',
            options: const CallOptions(idempotencyKey: 'job-1'),
          );

      expect(adapter.calls.single.header('idempotency-key'), 'job-1');
    });

    test('carry a cancel token', () {
      final adapter = MockAdapter([
        MockResponse(json: {'data': <String, Object?>{}}),
      ]);
      final token = CancelToken()..cancel();

      expect(
        clientWith(adapter)
            .articles
            .get('art_1', options: CallOptions(cancelToken: token)),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('lists with a cursor', () {
    test('notes and events keep the cursor that sits beside data', () async {
      final adapter = MockAdapter([
        const MockResponse(
          json: {
            'data': [
              {'id': 'note_1', 'body': 'hi'},
            ],
            'next_cursor': 'older',
          },
        ),
        const MockResponse(
          json: {
            'data': [
              {'id': 7, 'type': 'post.updated', 'resource_id': 'sub_1'},
            ],
            'pagination': {'limit': 25, 'has_more': true, 'next_cursor': 7},
          },
        ),
      ]);
      final client = clientWith(adapter);

      final notes = await client.messages.listNotes('th_1');
      expect(notes.data.single.body, 'hi');
      expect(notes.nextCursor, 'older');

      final events = await client.events.list();
      expect(events.data.single.id, 7);
      expect(events.data.single.type, ProjectEventType.postUpdated);
      expect(events.data.single.toString(), contains('sub_1'));
      expect(events.limit, 25);
      expect(events.hasMore, isTrue);
      expect(events.nextCursor, 7);
    });

    test('a response without a list is an error, not an empty page', () {
      final adapter = MockAdapter([
        const MockResponse(json: {'data': null}),
      ]);

      expect(
        clientWith(adapter).events.list(),
        throwsA(isA<SupDeskApiException>()),
      );
    });

    test('a handoff returns the thread and the note', () async {
      final adapter = MockAdapter([
        const MockResponse(
          json: {
            'data': {
              'thread': {'id': 'th_1'},
              'note': {'id': 'note_1'},
            },
          },
        ),
      ]);

      final result =
          await clientWith(adapter).messages.handoff('th_1', note: 'x');

      expect(result.thread.id, 'th_1');
      expect(result.note.id, 'note_1');
    });
  });

  group('paging across resources', () {
    test('streams every page of submissions', () async {
      final adapter = MockAdapter([
        MockResponse(
          json: pageOf(
            [
              {'id': 'sub_1'},
              {'id': 'sub_2'},
            ],
            limit: 2,
            hasMore: true,
          ),
        ),
        MockResponse(
          json: pageOf(
            [
              {'id': 'sub_3'},
            ],
            limit: 2,
            offset: 2,
          ),
        ),
      ]);

      final page = await clientWith(adapter).submissions.list(limit: 2);
      final ids = await page.autoPaging().map((s) => s.id).toList();

      expect(ids, ['sub_1', 'sub_2', 'sub_3']);
      expect(adapter.calls, hasLength(2));
      expect(adapter.calls.last.uri.query, 'limit=2&offset=2');
    });

    test('search returns a plain ranked list, not a page', () async {
      final adapter = MockAdapter([
        const MockResponse(
          json: {
            'data': [
              {'id': 'art_1', 'title': 'Export', 'rank': 0.8},
              {'id': 'art_2', 'title': 'Import', 'rank': 0.2},
            ],
          },
        ),
      ]);

      final results = await clientWith(adapter).articles.search('port');

      expect(results, hasLength(2));
      expect(results.first.rank, 0.8);
      expect(results.last.id, 'art_2');
    });
  });
}

import '../core/pagination.dart';
import '../core/query.dart';
import '../models/common.dart';
import '../models/json.dart';
import '../models/messages.dart';
import 'base.dart';

/// Support conversations.
///
/// A thread is the conversation; [addMessage] appends a reply to one.
class Messages extends APIResource {
  /// Binds the resource to a transport.
  Messages(super.client);

  /// `GET /messages` — the returned [Page] streams every page of threads.
  ///
  /// Pass `claimed: false` for only the threads nobody has claimed.
  Future<Page<Thread>> list({
    ThreadStatus? status,
    ThreadPriority? priority,
    bool? claimed,
    String? externalId,
    DateTime? updatedAfter,
    ThreadSort? sort,
    SortOrder? order,
    int? limit,
    int? offset,
    CallOptions? options,
  }) =>
      listPage<Thread>(
        '/messages',
        {
          'status': status?.value,
          'priority': priority?.value,
          'claimed': claimed,
          'external_id': externalId,
          'updated_after': updatedAfter?.toUtc().toIso8601String(),
          'sort': sort?.value,
          'order': order?.value,
          'limit': limit,
          'offset': offset,
        },
        Thread.fromJson,
        options: options,
      );

  /// `GET /messages/:threadId` — includes the thread's messages.
  Future<ThreadWithMessages> get(String threadId, {CallOptions? options}) =>
      requestObject(
        'GET',
        '/messages/${encodePathSegment(threadId)}',
        ThreadWithMessages.fromJson,
        options: options,
      );

  /// `POST /messages` — opens a thread with its initial message.
  ///
  /// By default [body] is from your team and is emailed to the customer. Pass
  /// [MessageSender.endUser] as [sender] when it is the customer's own words,
  /// passed on by your form; [body] is then required.
  ///
  /// [externalId] is your own id, unique per project: creating again with the
  /// same one returns the existing thread and notifies nobody. `notify: false`
  /// records the thread without notifying anyone.
  Future<ThreadWithMessages> create({
    required String email,
    String? name,
    String? subject,
    String? body,
    MessageSender? sender,
    ThreadPriority? priority,
    String? externalId,
    bool? notify,
    SupDeskLocale? locale,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/messages',
        ThreadWithMessages.fromJson,
        body: pruneNulls({
          'email': email,
          'name': name,
          'subject': subject,
          'body': body,
          'sender': sender?.value,
          'priority': priority?.value,
          'external_id': externalId,
          'notify': notify,
          'locale': locale?.value,
        }),
        options: options,
      );

  /// `PATCH /messages/:threadId` — returns the thread without its messages.
  ///
  /// Pass the [Thread.updatedAt] you last read as [ifMatch] to write nothing,
  /// and throw a `PreconditionFailedException`, if the thread changed since. An
  /// empty [subject] clears it.
  Future<Thread> update(
    String threadId, {
    ThreadStatus? status,
    String? subject,
    ThreadPriority? priority,
    DateTime? ifMatch,
    CallOptions? options,
  }) =>
      requestObject(
        'PATCH',
        '/messages/${encodePathSegment(threadId)}',
        Thread.fromJson,
        body: pruneNulls({
          'status': status?.value,
          'subject': subject,
          'priority': priority?.value,
        }),
        options: ifMatch == null ? options : _withIfMatch(options, ifMatch),
      );

  /// `DELETE /messages/:threadId`
  Future<void> delete(String threadId, {CallOptions? options}) => requestEmpty(
        'DELETE',
        '/messages/${encodePathSegment(threadId)}',
        options: options,
      );

  /// `POST /messages/:threadId/messages` — appends a reply.
  ///
  /// `notify: false` records it without notifying anyone.
  Future<Message> addMessage(
    String threadId, {
    required String body,
    MessageSender? sender,
    SupDeskLocale? locale,
    bool? notify,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/messages/${encodePathSegment(threadId)}/messages',
        Message.fromJson,
        body: pruneNulls({
          'body': body,
          'sender': sender?.value,
          'locale': locale?.value,
          'notify': notify,
        }),
        options: options,
      );

  /// `POST /messages/:threadId/claim` — takes ownership of a thread.
  ///
  /// Throws a `ConflictException` if another key holds it. Claiming a thread you
  /// already hold succeeds, which is also how a claim is kept alive: one not
  /// refreshed for 60 minutes can be taken by anyone. `force: true` takes over a
  /// live claim and needs the `admin` scope.
  Future<Thread> claim(
    String threadId, {
    bool? force,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/messages/${encodePathSegment(threadId)}/claim',
        Thread.fromJson,
        body: pruneNulls({'force': force}),
        options: options,
      );

  /// `POST /messages/:threadId/release` — gives up a claim.
  ///
  /// `force: true` releases another key's claim and needs the `admin` scope.
  Future<Thread> release(
    String threadId, {
    bool? force,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/messages/${encodePathSegment(threadId)}/release',
        Thread.fromJson,
        body: pruneNulls({'force': force}),
        options: options,
      );

  /// `POST /messages/:threadId/handoff` — releases a claim and leaves a note in
  /// one step.
  Future<ThreadHandoff> handoff(
    String threadId, {
    required String note,
    String? to,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/messages/${encodePathSegment(threadId)}/handoff',
        ThreadHandoff.fromJson,
        body: pruneNulls({'note': note, 'to': to}),
        options: options,
      );

  /// `GET /messages/:threadId/notes` — notes left through the API, newest page
  /// first.
  ///
  /// Notes a teammate wrote in the console are not included.
  Future<ThreadNoteList> listNotes(
    String threadId, {
    int? limit,
    String? cursor,
    CallOptions? options,
  }) =>
      requestEnvelope(
        '/messages/${encodePathSegment(threadId)}/notes',
        ThreadNoteList.fromJson,
        query: {'limit': limit, 'cursor': cursor},
        options: options,
      );

  /// `POST /messages/:threadId/notes` — never shown to the customer.
  Future<ThreadNote> addNote(
    String threadId, {
    required String body,
    CallOptions? options,
  }) =>
      requestObject(
        'POST',
        '/messages/${encodePathSegment(threadId)}/notes',
        ThreadNote.fromJson,
        body: {'body': body},
        options: options,
      );
}

CallOptions _withIfMatch(CallOptions? options, DateTime updatedAt) =>
    CallOptions(
      timeout: options?.timeout,
      headers: {
        ...?options?.headers,
        'if-match': updatedAt.toUtc().toIso8601String(),
      },
      cancelToken: options?.cancelToken,
      idempotencyKey: options?.idempotencyKey,
    );

import 'common.dart';
import 'json.dart';

/// One message inside a support thread.
class Message {
  /// Creates a message.
  const Message({
    required this.id,
    required this.sender,
    required this.body,
    required this.via,
    this.memberId,
    this.createdAt,
    this.agentName,
  });

  /// Reads a message object.
  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: stringOrEmpty(json['id']),
        sender: MessageSender(stringOrEmpty(json['sender'])),
        body: stringOrEmpty(json['body']),
        via: stringOrEmpty(json['via']),
        memberId: stringOrNull(json['member_id']),
        createdAt: dateTimeOrNull(json['created_at']),
        agentName: stringOrNull(json['agent_name']),
      );

  /// Server-assigned identifier.
  final String id;

  /// Who wrote it.
  final MessageSender sender;

  /// Message text.
  final String body;

  /// Channel the message arrived through.
  final String via;

  /// Set when a workspace member sent the message, `null` otherwise.
  final String? memberId;

  /// When it was sent.
  final DateTime? createdAt;

  /// Name of the agent key that wrote it, `null` otherwise.
  final String? agentName;

  /// The wire representation.
  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender.value,
        'member_id': memberId,
        'body': body,
        'via': via,
        'created_at': createdAt?.toIso8601String(),
        'agent_name': agentName,
      };

  @override
  String toString() => 'Message(id: $id, sender: ${sender.value})';

  @override
  bool operator ==(Object other) =>
      other is Message &&
      other.id == id &&
      other.sender == sender &&
      other.body == body &&
      other.via == via &&
      other.memberId == memberId &&
      other.createdAt == createdAt &&
      other.agentName == agentName;

  @override
  int get hashCode =>
      Object.hash(id, sender, body, via, memberId, createdAt, agentName);
}

/// A support conversation.
class Thread {
  /// Creates a thread.
  const Thread({
    required this.id,
    required this.endUserId,
    required this.subject,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.moderationStatus = const ModerationStatus(''),
    this.priority = const ThreadPriority(''),
    this.externalId,
    this.claimedByKeyId,
    this.claimedAt,
  });

  /// Reads a thread object from a list response.
  factory Thread.fromJson(Map<String, dynamic> json) => Thread(
        id: stringOrEmpty(json['id']),
        endUserId: stringOrEmpty(json['end_user_id']),
        subject: stringOrEmpty(json['subject']),
        status: ThreadStatus(stringOrEmpty(json['status'])),
        createdAt: dateTimeOrNull(json['created_at']),
        updatedAt: dateTimeOrNull(json['updated_at']),
        moderationStatus: ModerationStatus(
          stringOrEmpty(json['moderation_status']),
        ),
        priority: ThreadPriority(stringOrEmpty(json['priority'])),
        externalId: stringOrNull(json['external_id']),
        claimedByKeyId: stringOrNull(json['claimed_by_key_id']),
        claimedAt: dateTimeOrNull(json['claimed_at']),
      );

  /// Server-assigned identifier.
  final String id;

  /// The end user this conversation is with.
  final String endUserId;

  /// Conversation subject line.
  final String subject;

  /// Whether the thread is still open.
  final ThreadStatus status;

  /// When the thread was opened.
  final DateTime? createdAt;

  /// When the thread last changed.
  ///
  /// Pass it as `ifMatch` to `messages.update` to write only if nothing changed
  /// since.
  final DateTime? updatedAt;

  /// Spam verdict from the portal or contact form. Threads made through the API
  /// are not assessed.
  final ModerationStatus moderationStatus;

  /// How urgent the thread is.
  final ThreadPriority priority;

  /// Your own id for the thread, when you created it with one.
  final String? externalId;

  /// The API key holding the claim, or `null` when unclaimed.
  final String? claimedByKeyId;

  /// When the claim was taken or last refreshed.
  final DateTime? claimedAt;

  /// The wire representation.
  Map<String, dynamic> toJson() => {
        'id': id,
        'end_user_id': endUserId,
        'subject': subject,
        'status': status.value,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'moderation_status': moderationStatus.value,
        'priority': priority.value,
        'external_id': externalId,
        'claimed_by_key_id': claimedByKeyId,
        'claimed_at': claimedAt?.toIso8601String(),
      };

  @override
  String toString() =>
      'Thread(id: $id, status: ${status.value}, subject: $subject)';

  @override
  bool operator ==(Object other) =>
      other is Thread &&
      other.runtimeType == runtimeType &&
      other.id == id &&
      other.endUserId == endUserId &&
      other.subject == subject &&
      other.status == status &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.moderationStatus == moderationStatus &&
      other.priority == priority &&
      other.externalId == externalId &&
      other.claimedByKeyId == claimedByKeyId &&
      other.claimedAt == claimedAt;

  @override
  int get hashCode => Object.hash(
        id,
        endUserId,
        subject,
        status,
        createdAt,
        updatedAt,
        moderationStatus,
        priority,
        externalId,
        claimedByKeyId,
        claimedAt,
      );
}

/// A thread fetched by id, which includes its messages.
class ThreadWithMessages extends Thread {
  /// Creates a thread with its messages.
  const ThreadWithMessages({
    required super.id,
    required super.endUserId,
    required super.subject,
    required super.status,
    required this.messages,
    super.createdAt,
    super.updatedAt,
    super.moderationStatus,
    super.priority,
    super.externalId,
    super.claimedByKeyId,
    super.claimedAt,
  });

  /// Reads a thread object that carries a `messages` array.
  factory ThreadWithMessages.fromJson(Map<String, dynamic> json) =>
      ThreadWithMessages(
        id: stringOrEmpty(json['id']),
        endUserId: stringOrEmpty(json['end_user_id']),
        subject: stringOrEmpty(json['subject']),
        status: ThreadStatus(stringOrEmpty(json['status'])),
        createdAt: dateTimeOrNull(json['created_at']),
        updatedAt: dateTimeOrNull(json['updated_at']),
        moderationStatus: ModerationStatus(
          stringOrEmpty(json['moderation_status']),
        ),
        priority: ThreadPriority(stringOrEmpty(json['priority'])),
        externalId: stringOrNull(json['external_id']),
        claimedByKeyId: stringOrNull(json['claimed_by_key_id']),
        claimedAt: dateTimeOrNull(json['claimed_at']),
        messages: objectList(json['messages'])
            .map(Message.fromJson)
            .toList(growable: false),
      );

  /// Messages in the conversation, oldest first.
  final List<Message> messages;

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'messages': messages.map((message) => message.toJson()).toList(),
      };

  @override
  String toString() => 'ThreadWithMessages(id: $id, status: ${status.value}, '
      '${messages.length} messages)';

  @override
  bool operator ==(Object other) =>
      other is ThreadWithMessages &&
      super == other &&
      listEquals(other.messages, messages);

  @override
  int get hashCode => Object.hash(super.hashCode, Object.hashAll(messages));
}

/// An internal note: your team and other API keys can read it, the customer
/// never can.
class ThreadNote {
  /// Creates a note.
  const ThreadNote({
    required this.id,
    required this.threadId,
    required this.body,
    this.agentName,
    this.createdAt,
  });

  /// Reads a note object.
  factory ThreadNote.fromJson(Map<String, dynamic> json) => ThreadNote(
        id: stringOrEmpty(json['id']),
        threadId: stringOrEmpty(json['thread_id']),
        body: stringOrEmpty(json['body']),
        agentName: stringOrNull(json['agent_name']),
        createdAt: dateTimeOrNull(json['created_at']),
      );

  /// Server-assigned identifier.
  final String id;

  /// The thread the note is on.
  final String threadId;

  /// Note text.
  final String body;

  /// Name of the agent key that wrote it, `null` for an unnamed key.
  final String? agentName;

  /// When it was written.
  final DateTime? createdAt;

  /// The wire representation.
  Map<String, dynamic> toJson() => {
        'id': id,
        'thread_id': threadId,
        'body': body,
        'agent_name': agentName,
        'created_at': createdAt?.toIso8601String(),
      };

  @override
  String toString() => 'ThreadNote(id: $id, thread: $threadId)';

  @override
  bool operator ==(Object other) =>
      other is ThreadNote &&
      other.id == id &&
      other.threadId == threadId &&
      other.body == body &&
      other.agentName == agentName &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, threadId, body, agentName, createdAt);
}

/// One page of notes. The first page holds the newest; each page is oldest
/// first.
class ThreadNoteList {
  /// Creates a page of notes.
  const ThreadNoteList({required this.data, this.nextCursor});

  /// Reads a notes response.
  factory ThreadNoteList.fromJson(Map<String, dynamic> json) => ThreadNoteList(
        data: objectList(json['data'])
            .map(ThreadNote.fromJson)
            .toList(growable: false),
        nextCursor: stringOrNull(json['next_cursor']),
      );

  /// The notes on this page.
  final List<ThreadNote> data;

  /// Pass as `cursor` for the next-older page; `null` when there is none.
  final String? nextCursor;
}

/// The released thread and the note left on it.
class ThreadHandoff {
  /// Creates a handoff result.
  const ThreadHandoff({required this.thread, required this.note});

  /// Reads a handoff response.
  factory ThreadHandoff.fromJson(Map<String, dynamic> json) => ThreadHandoff(
        thread: Thread.fromJson(objectOrNull(json['thread']) ?? const {}),
        note: ThreadNote.fromJson(objectOrNull(json['note']) ?? const {}),
      );

  /// The thread, now unclaimed.
  final Thread thread;

  /// The note that was left.
  final ThreadNote note;
}

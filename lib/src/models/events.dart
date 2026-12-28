import 'json.dart';

/// The kind of an entry in the project's change feed.
///
/// Webhook deliveries use `SupDeskWebhookEventType` instead.
extension type const ProjectEventType(String value) {
  /// A thread was opened.
  static const ProjectEventType threadCreated =
      ProjectEventType('thread.created');

  /// A thread changed.
  static const ProjectEventType threadUpdated =
      ProjectEventType('thread.updated');

  /// A customer reply reopened a thread.
  static const ProjectEventType threadReopened =
      ProjectEventType('thread.reopened');

  /// A thread was deleted.
  static const ProjectEventType threadDeleted =
      ProjectEventType('thread.deleted');

  /// A key claimed a thread.
  static const ProjectEventType threadClaimed =
      ProjectEventType('thread.claimed');

  /// A claim was given up.
  static const ProjectEventType threadReleased =
      ProjectEventType('thread.released');

  /// A thread was handed off.
  static const ProjectEventType threadHandedOff =
      ProjectEventType('thread.handed_off');

  /// A message was added to a thread.
  static const ProjectEventType messageCreated =
      ProjectEventType('message.created');

  /// A note was left on a thread.
  static const ProjectEventType noteCreated = ProjectEventType('note.created');

  /// A post was edited.
  static const ProjectEventType postUpdated = ProjectEventType('post.updated');

  /// A post was deleted.
  static const ProjectEventType postDeleted = ProjectEventType('post.deleted');

  /// Every documented value.
  static const List<ProjectEventType> values = [
    threadCreated,
    threadUpdated,
    threadReopened,
    threadDeleted,
    threadClaimed,
    threadReleased,
    threadHandedOff,
    messageCreated,
    noteCreated,
    postUpdated,
    postDeleted,
  ];
}

/// One entry in the project's change feed.
class ProjectEvent {
  /// Creates an event.
  const ProjectEvent({
    required this.id,
    required this.type,
    required this.resourceType,
    required this.resourceId,
    required this.data,
    this.actorName,
    this.createdAt,
  });

  /// Reads an event object.
  factory ProjectEvent.fromJson(Map<String, dynamic> json) => ProjectEvent(
        id: intOrZero(json['id']),
        type: ProjectEventType(stringOrEmpty(json['type'])),
        resourceType: stringOrEmpty(json['resource_type']),
        resourceId: stringOrEmpty(json['resource_id']),
        data: objectOrNull(json['data']) ?? const {},
        actorName: stringOrNull(json['actor_name']),
        createdAt: dateTimeOrNull(json['created_at']),
      );

  /// Increases with every event; doubles as the feed's cursor.
  final int id;

  /// What happened.
  final ProjectEventType type;

  /// What it happened to: `thread`, `message` or `post`.
  final String resourceType;

  /// Identifier of that resource.
  final String resourceId;

  /// Event payload, shaped by [type].
  final Map<String, dynamic> data;

  /// Name of the agent key that caused it, `null` otherwise.
  final String? actorName;

  /// When it happened.
  final DateTime? createdAt;

  @override
  String toString() =>
      'ProjectEvent(id: $id, type: ${type.value}, resource: $resourceId)';
}

/// One page of the change feed, oldest event first.
class EventList {
  /// Creates a page of events.
  const EventList({
    required this.data,
    required this.limit,
    required this.hasMore,
    required this.nextCursor,
  });

  /// Reads an events response.
  factory EventList.fromJson(Map<String, dynamic> json) {
    final pagination = objectOrNull(json['pagination']) ?? const {};

    return EventList(
      data: objectList(json['data'])
          .map(ProjectEvent.fromJson)
          .toList(growable: false),
      limit: intOrZero(pagination['limit']),
      hasMore: boolOrFalse(pagination['has_more']),
      nextCursor: intOrZero(pagination['next_cursor']),
    );
  }

  /// The events on this page.
  final List<ProjectEvent> data;

  /// The page size that was applied.
  final int limit;

  /// Whether more events are already waiting.
  final bool hasMore;

  /// Store this and pass it as `after` next time, even when [data] is empty.
  final int nextCursor;
}

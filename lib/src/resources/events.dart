import '../models/events.dart';
import 'base.dart';

/// The project's change feed.
class Events extends APIResource {
  /// Binds the resource to a transport.
  Events(super.client);

  /// `GET /events` — what changed in the project, oldest first.
  ///
  /// Not auto-paging: store [EventList.nextCursor] and pass it as [after] next
  /// time. Events are kept for 90 days.
  Future<EventList> list({
    int? after,
    ProjectEventType? type,
    int? limit,
    CallOptions? options,
  }) =>
      requestEnvelope(
        '/events',
        EventList.fromJson,
        query: {'after': after, 'type': type?.value, 'limit': limit},
        options: options,
      );
}

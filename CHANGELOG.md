## 0.3.0

### Breaking

- `messages.update` returns `Thread`, not `ThreadWithMessages`. The API never sent
  `messages` in that response, so the list was always empty.
- `maxRequestBytes` is 1,000,000, the limit the API enforces, not 1,048,576.

### Added

- `customers`: `list`, `get`, `create`, `update` (including linking), `unlink` and `delete`.
- `events.list`, the project's change feed.
- `submissions` and `feedback`: `update`, `delete`, `device` on create and `deviceContext` on
  the post.
- `messages`: `claim`, `release`, `handoff`, `listNotes` and `addNote`.
- `messages.list` filters `priority`, `claimed`, `externalId`, `updatedAfter`, `sort` and
  `order`; `sender`, `priority`, `externalId` and `notify` on `messages.create`; `priority` on
  `messages.update`; `notify` on `messages.addMessage`.
- `ThreadStatus.wontFix`, and `priority`, `moderationStatus`, `externalId`, `claimedByKeyId`,
  `claimedAt` and `updatedAt` on `Thread`, `agentName` on `Message`.
- `CallOptions.idempotencyKey`, which also makes a failed `POST` safe to retry, and `ifMatch`
  on `messages.update`.
- `ForbiddenException` is back after its removal in 0.2.0: the API returns the `forbidden`
  code when a key lacks a scope. Also `ConflictException`, `PreconditionFailedException` and
  `SupDeskApiException.details`.
- Webhooks: `event.id`, the `post.merged` event, and `verifyWebhookSignatureV2` and
  `constructEventV2FromHeaders`, which reject replayed deliveries.
- `SupDeskLocale.changelogValues`, the 26 languages a changelog entry accepts,
  `BetaProgramStatus`, and `BetaTesterStatus.declined` and `.revoked`.

### Fixed

- The docs for changelog labels. The API accepts only `new`, `improved` and `fixed`, in
  lowercase, and silently drops anything else.

## 0.2.0

### Removed

- **`ForbiddenException` and `SupDeskErrorCode.forbidden`.** SupDesk no longer returns the
  `forbidden` code — write access is available on every plan now, and the plan gate was the
  only thing that raised it. A 403 arriving from somewhere else (a proxy, a WAF) surfaces
  as the base `SupDeskApiException` with its status and body intact. Delete any
  `on ForbiddenException` clause; `on SupDeskApiException` covers it.

### Added

- `PostStatus.backlog`.
- `isPrivate` and `moderationStatus` on `Submission` and `Feedback`, plus the
  `ModerationStatus` union (`published`, `pending`, `spam`). Every post created through the
  API now runs the same spam assessment as one filed from the portal; a held post triggers
  no notifications and waits in Spam & moderation in the console.
- `SupDeskLocale.ar`, `.he` and `.hi` — eleven locales in total.

### Changed

- Writes no longer require a paid plan, and the dartdoc, README and examples say so. What
  is still metered is creation: `submissions.create` and `feedback.create` count against
  the monthly submission quota and raise `LimitReachedException` at the cap.

## 0.1.0

- Initial release.
- `SupDesk` client covering submissions, feedback, changelog, messages, waitlist,
  beta programs and testers, help center articles and article categories.
- Auto-paging `Page<T>` with `autoPaging()` streams over every remaining page.
- Typed exception hierarchy dispatched on the API's `error.code`, including the
  two distinct 429s (`rate_limited` vs `limit_reached`).
- Exponential backoff with jitter that honours `Retry-After` and never replays a
  metered `POST` by default.
- HMAC-SHA256 webhook signature verification with constant-time comparison.

/// Shared workflow status across submissions and feedback.
///
/// Declared as an extension type over [String] rather than an `enum`: a status
/// SupDesk adds server-side stays representable and comparable instead of
/// crashing a client that predates it, while the documented values still
/// autocomplete.
extension type const PostStatus(String value) {
  /// Captured, but not yet triaged onto the roadmap.
  static const PostStatus backlog = PostStatus('backlog');

  /// Newly filed, not yet triaged.
  static const PostStatus open = PostStatus('open');

  /// Accepted and scheduled.
  static const PostStatus planned = PostStatus('planned');

  /// Being worked on.
  static const PostStatus inProgress = PostStatus('in_progress');

  /// Shipped.
  static const PostStatus done = PostStatus('done');

  /// Every documented value.
  static const List<PostStatus> values = [
    backlog,
    open,
    planned,
    inProgress,
    done,
  ];
}

/// What kind of thing a submission describes.
extension type const SubmissionType(String value) {
  /// Something is broken.
  static const SubmissionType bug = SubmissionType('bug');

  /// Something is missing.
  static const SubmissionType feature = SubmissionType('feature');

  /// Every documented value.
  static const List<SubmissionType> values = [bug, feature];
}

/// Where a post sits in spam moderation.
///
/// Every post created through the API runs the same spam assessment as one filed
/// from the portal. A held post triggers no notifications and waits in Spam &
/// moderation in the console for a team member to review.
extension type const ModerationStatus(String value) {
  /// Approved, and visible wherever the post belongs.
  static const ModerationStatus published = ModerationStatus('published');

  /// Held for review.
  static const ModerationStatus pending = ModerationStatus('pending');

  /// Held as spam.
  static const ModerationStatus spam = ModerationStatus('spam');

  /// Every documented value.
  static const List<ModerationStatus> values = [published, pending, spam];
}

/// Languages SupDesk accepts for end-user notification emails and content.
///
/// A changelog entry can be written in more languages than notification emails
/// are sent in: [values] works everywhere, [changelogValues] only there.
///
/// Named `SupDeskLocale` rather than `Locale` so it never collides with
/// `dart:ui`'s or `package:intl`'s.
extension type const SupDeskLocale(String value) {
  /// English.
  static const SupDeskLocale en = SupDeskLocale('en');

  /// Arabic.
  static const SupDeskLocale ar = SupDeskLocale('ar');

  /// German.
  static const SupDeskLocale de = SupDeskLocale('de');

  /// Spanish.
  static const SupDeskLocale es = SupDeskLocale('es');

  /// French.
  static const SupDeskLocale fr = SupDeskLocale('fr');

  /// Hebrew.
  static const SupDeskLocale he = SupDeskLocale('he');

  /// Hindi.
  static const SupDeskLocale hi = SupDeskLocale('hi');

  /// Italian.
  static const SupDeskLocale it = SupDeskLocale('it');

  /// Japanese.
  static const SupDeskLocale ja = SupDeskLocale('ja');

  /// Russian.
  static const SupDeskLocale ru = SupDeskLocale('ru');

  /// Chinese.
  static const SupDeskLocale zh = SupDeskLocale('zh');

  /// Czech. Changelog entries only.
  static const SupDeskLocale cs = SupDeskLocale('cs');

  /// Danish. Changelog entries only.
  static const SupDeskLocale da = SupDeskLocale('da');

  /// Finnish. Changelog entries only.
  static const SupDeskLocale fi = SupDeskLocale('fi');

  /// Indonesian. Changelog entries only.
  static const SupDeskLocale id = SupDeskLocale('id');

  /// Korean. Changelog entries only.
  static const SupDeskLocale ko = SupDeskLocale('ko');

  /// Dutch. Changelog entries only.
  static const SupDeskLocale nl = SupDeskLocale('nl');

  /// Norwegian. Changelog entries only.
  static const SupDeskLocale no = SupDeskLocale('no');

  /// Polish. Changelog entries only.
  static const SupDeskLocale pl = SupDeskLocale('pl');

  /// Portuguese. Changelog entries only.
  static const SupDeskLocale pt = SupDeskLocale('pt');

  /// Swedish. Changelog entries only.
  static const SupDeskLocale sv = SupDeskLocale('sv');

  /// Thai. Changelog entries only.
  static const SupDeskLocale th = SupDeskLocale('th');

  /// Turkish. Changelog entries only.
  static const SupDeskLocale tr = SupDeskLocale('tr');

  /// Ukrainian. Changelog entries only.
  static const SupDeskLocale uk = SupDeskLocale('uk');

  /// Vietnamese. Changelog entries only.
  static const SupDeskLocale vi = SupDeskLocale('vi');

  /// Traditional Chinese. Changelog entries only.
  static const SupDeskLocale zhTw = SupDeskLocale('zh-TW');

  /// Every language accepted wherever a locale is.
  static const List<SupDeskLocale> values = [
    en,
    ar,
    de,
    es,
    fr,
    he,
    hi,
    it,
    ja,
    ru,
    zh,
  ];

  /// Every language a changelog entry can be written in.
  static const List<SupDeskLocale> changelogValues = [
    ...values,
    cs,
    da,
    fi,
    id,
    ko,
    nl,
    no,
    pl,
    pt,
    sv,
    th,
    tr,
    uk,
    vi,
    zhTw,
  ];
}

/// Publication state of a changelog entry.
extension type const ChangelogStatus(String value) {
  /// Not visible to end users.
  static const ChangelogStatus draft = ChangelogStatus('draft');

  /// Queued for a future publish date.
  static const ChangelogStatus scheduled = ChangelogStatus('scheduled');

  /// Live.
  static const ChangelogStatus published = ChangelogStatus('published');

  /// Every documented value.
  static const List<ChangelogStatus> values = [draft, scheduled, published];
}

/// Whether a support conversation is still accepting replies.
///
/// A customer message reopens a [closed] thread; a [wontFix] thread stays
/// closed. Setting [wontFix], or changing the status of a [wontFix] thread,
/// needs a key with the `admin` scope.
extension type const ThreadStatus(String value) {
  /// Accepting replies.
  static const ThreadStatus open = ThreadStatus('open');

  /// Resolved.
  static const ThreadStatus closed = ThreadStatus('closed');

  /// Closed for good, even if the customer writes again.
  static const ThreadStatus wontFix = ThreadStatus('wont_fix');

  /// Every documented value.
  static const List<ThreadStatus> values = [open, closed, wontFix];
}

/// How urgent a support conversation is.
extension type const ThreadPriority(String value) {
  /// Can wait.
  static const ThreadPriority low = ThreadPriority('low');

  /// The default.
  static const ThreadPriority normal = ThreadPriority('normal');

  /// Ahead of the queue.
  static const ThreadPriority high = ThreadPriority('high');

  /// Needs attention now.
  static const ThreadPriority urgent = ThreadPriority('urgent');

  /// Every documented value.
  static const List<ThreadPriority> values = [low, normal, high, urgent];
}

/// What to order a list of threads by.
extension type const ThreadSort(String value) {
  /// When the thread was opened. The default.
  static const ThreadSort createdAt = ThreadSort('created_at');

  /// When the thread last changed.
  static const ThreadSort updatedAt = ThreadSort('updated_at');

  /// Every documented value.
  static const List<ThreadSort> values = [createdAt, updatedAt];
}

/// The direction a list is ordered in.
extension type const SortOrder(String value) {
  /// Oldest first.
  static const SortOrder ascending = SortOrder('asc');

  /// Newest first. The default.
  static const SortOrder descending = SortOrder('desc');

  /// Every documented value.
  static const List<SortOrder> values = [ascending, descending];
}

/// Who wrote a message in a thread.
extension type const MessageSender(String value) {
  /// The person who opened the thread.
  static const MessageSender endUser = MessageSender('end_user');

  /// Someone on the workspace team.
  static const MessageSender member = MessageSender('member');

  /// SupDesk itself.
  static const MessageSender system = MessageSender('system');

  /// Every documented value.
  static const List<MessageSender> values = [endUser, member, system];
}

/// Where a signup sits in the waitlist queue.
extension type const WaitlistStatus(String value) {
  /// Still queued.
  static const WaitlistStatus waiting = WaitlistStatus('waiting');

  /// Sent an invitation.
  static const WaitlistStatus invited = WaitlistStatus('invited');

  /// Accepted the invitation.
  static const WaitlistStatus joined = WaitlistStatus('joined');

  /// Every documented value.
  static const List<WaitlistStatus> values = [waiting, invited, joined];
}

/// Publication state of a help center article.
extension type const ArticleStatus(String value) {
  /// Not visible in the help center.
  static const ArticleStatus draft = ArticleStatus('draft');

  /// Live.
  static const ArticleStatus published = ArticleStatus('published');

  /// Retired but retained.
  static const ArticleStatus archived = ArticleStatus('archived');

  /// Every documented value.
  static const List<ArticleStatus> values = [draft, published, archived];
}

/// Lifecycle state of a beta program.
///
/// Implements [String], so it can be passed and compared wherever a program's
/// plain-string `status` is used.
extension type const BetaProgramStatus(String value) implements String {
  /// Not open yet.
  static const BetaProgramStatus draft = BetaProgramStatus('draft');

  /// Running.
  static const BetaProgramStatus active = BetaProgramStatus('active');

  /// Finished.
  static const BetaProgramStatus closed = BetaProgramStatus('closed');

  /// Every documented value.
  static const List<BetaProgramStatus> values = [draft, active, closed];
}

/// Whether a beta tester has accepted their invitation.
extension type const BetaTesterStatus(String value) {
  /// Invited, not yet accepted.
  static const BetaTesterStatus invited = BetaTesterStatus('invited');

  /// Participating.
  static const BetaTesterStatus joined = BetaTesterStatus('joined');

  /// Turned the invitation down.
  static const BetaTesterStatus declined = BetaTesterStatus('declined');

  /// Removed from the program.
  static const BetaTesterStatus revoked = BetaTesterStatus('revoked');

  /// Every documented value.
  static const List<BetaTesterStatus> values = [
    invited,
    joined,
    declined,
    revoked,
  ];
}

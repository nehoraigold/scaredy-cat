/// A page the tool couldn't download or read, so its film isn't exported.
class UnreadablePage {
  const UnreadablePage(this.url, this.reason);

  final Uri url;
  final String reason;

  Map<String, Object?> toJson() => {'url': '$url', 'reason': reason};
}

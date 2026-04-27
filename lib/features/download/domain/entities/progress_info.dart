class ProgressInfo {
  final int received;
  final int? total;

  ProgressInfo({
    required this.received,
    this.total,
  });

  double? get percentage {
    if (total == null || total == 0) return null;
    return received / total!;
  }
}
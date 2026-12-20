import 'dart:io';

class KernelVersion implements Comparable<KernelVersion> {
  const KernelVersion(this.major, this.minor, [this.release = '']);

  final int major;
  final int minor;
  final String release;

  static const KernelVersion decoy222Minimum = KernelVersion(4, 19);

  static final RegExp _release = RegExp(r'^(\d+)\.(\d+)(\.\d+)?');

  static KernelVersion? parse(String value) {
    for (final token in value.trim().split(RegExp(r'\s+'))) {
      final match = _release.firstMatch(token);
      if (match == null) continue;
      return KernelVersion(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        match.group(0)!,
      );
    }
    return null;
  }

  static KernelVersion? device() {
    if (!Platform.isAndroid && !Platform.isLinux) return null;
    return parse(Platform.operatingSystemVersion);
  }

  bool get carriesDecoy222 => compareTo(decoy222Minimum) >= 0;

  @override
  int compareTo(KernelVersion other) =>
      major != other.major ? major - other.major : minor - other.minor;

  @override
  String toString() => release.isEmpty ? '$major.$minor' : release;
}

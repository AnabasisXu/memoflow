import '../../data/models/local_memo.dart';

enum RandomWalkSourceScope { allMemos, exploreMemos }

enum RandomWalkMemoOrigin { localAll, explore }

class RandomWalkQuery {
  RandomWalkQuery({
    required this.source,
    required List<String> selectedTagKeys,
    required this.dateStartSec,
    required this.dateEndSecExclusive,
    required this.sampleLimit,
    required this.sampleSeed,
  }) : selectedTagKeys = List.unmodifiable(selectedTagKeys);

  final RandomWalkSourceScope source;
  final List<String> selectedTagKeys;
  final int? dateStartSec;
  final int? dateEndSecExclusive;
  final int sampleLimit;
  final int sampleSeed;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RandomWalkQuery &&
        other.source == source &&
        other.dateStartSec == dateStartSec &&
        other.dateEndSecExclusive == dateEndSecExclusive &&
        other.sampleLimit == sampleLimit &&
        other.sampleSeed == sampleSeed &&
        _sameList(other.selectedTagKeys, selectedTagKeys);
  }

  @override
  int get hashCode {
    return Object.hash(
      source,
      dateStartSec,
      dateEndSecExclusive,
      sampleLimit,
      sampleSeed,
      Object.hashAll(selectedTagKeys),
    );
  }

  static bool _sameList(List<String> a, List<String> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}

class RandomWalkDeckEntry {
  const RandomWalkDeckEntry.memo({
    required this.memo,
    required this.memoOrigin,
    this.creatorRef,
    this.creatorFallback = '',
  });

  final LocalMemo? memo;
  final RandomWalkMemoOrigin? memoOrigin;
  final String? creatorRef;
  final String creatorFallback;

  bool get isMemo => memo != null;

  String get key => 'memo:${memoOrigin!.name}:${memo!.uid}';

  String get revisionKey {
    final resolvedMemo = memo!;
    return [
      resolvedMemo.contentFingerprint,
      resolvedMemo.pinned.toString(),
      resolvedMemo.state,
      resolvedMemo.updateTime.microsecondsSinceEpoch.toString(),
      resolvedMemo.syncState.index.toString(),
      resolvedMemo.lastError ?? '',
      creatorRef ?? '',
      creatorFallback,
    ].join('|');
  }
}

class RandomWalkSignInRequiredException implements Exception {
  const RandomWalkSignInRequiredException();

  @override
  String toString() => 'RandomWalkSignInRequiredException';
}

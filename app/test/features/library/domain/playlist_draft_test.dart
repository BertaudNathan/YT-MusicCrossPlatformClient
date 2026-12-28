import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

PlaylistFieldFailure? _titleFailure(String raw) =>
    PlaylistTitle.create(raw).fold((_) => null, (failure) => failure);

PlaylistFieldFailure? _descriptionFailure(String raw) =>
    PlaylistDescription.create(raw).fold((_) => null, (failure) => failure);

void main() {
  group('PlaylistTitle', () {
    test('should keep a title without surrounding spaces', () {
      final title = PlaylistTitle.create('  Road trip  ');

      expect(title, isA<Success<PlaylistTitle, PlaylistFieldFailure>>());
      expect(title.fold((t) => t.value, (_) => ''), 'Road trip');
    });

    test('should refuse an empty title', () {
      expect(_titleFailure('   '), PlaylistFieldFailure.titleEmpty);
    });

    test('should accept 150 characters, counting emoji as one', () {
      expect(_titleFailure('a' * 150), isNull);
      expect(_titleFailure('🎸' * 150), isNull);
      expect(_titleFailure('a' * 151), PlaylistFieldFailure.titleTooLong);
    });

    test('should refuse HTML tags, YouTube does', () {
      expect(_titleFailure('<b>Rock</b>'), PlaylistFieldFailure.htmlTag);
      expect(_titleFailure('Rock <3'), isNull);
      expect(_titleFailure('1 < 2 > 0'), isNull);
    });
  });

  group('PlaylistDescription', () {
    test('should allow an empty description', () {
      expect(
        PlaylistDescription.create('  ').fold((d) => d.value, (_) => null),
        '',
      );
    });

    test('should accept 5000 characters at most', () {
      expect(_descriptionFailure('a' * 5000), isNull);
      expect(
        _descriptionFailure('a' * 5001),
        PlaylistFieldFailure.descriptionTooLong,
      );
    });

    test('should refuse HTML tags', () {
      expect(
        _descriptionFailure('See <a href="x">here</a>'),
        PlaylistFieldFailure.htmlTag,
      );
    });
  });

  group('PlaylistDraft', () {
    test('should be private unless chosen otherwise', () {
      final title = PlaylistTitle.create('Road trip')
          .fold((t) => t, (f) => throw StateError(f.code));

      final draft = PlaylistDraft(title: title);

      expect(draft.visibility, PlaylistVisibility.private);
      expect(draft.description.value, '');
      expect(draft.image, isNull);
    });
  });
}

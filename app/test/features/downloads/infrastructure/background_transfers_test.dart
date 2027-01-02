import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/background_transfers.dart';

import '../download_samples.dart';

final class _Downloader extends Mock implements FileDownloader;

final class _Tokens implements AccessTokenSource {
  String? token = 'ya29.first';
  final rejected = <String>[];

  Result<String, Failure> get _token => switch (token) {
    final token? => Success(token),
    null => const Err(SessionFailure.expired),
  };

  @override
  Future<Result<String, Failure>> accessToken() async => _token;

  @override
  Future<Result<String, Failure>> renewAfterRejection(String rejected) async {
    this.rejected.add(rejected);
    token = 'ya29.renewed';
    return _token;
  }
}

/// Paquet simulé : garde les tâches demandées et laisse le test envoyer ce
/// qui leur arrive.
final class _Harness {
  new() {
    when(
      () => downloader.registerCallbacks(
        group: any(named: 'group'),
        taskStatusCallback: any(named: 'taskStatusCallback'),
        taskProgressCallback: any(named: 'taskProgressCallback'),
      ),
    ).thenAnswer((call) {
      status = call.namedArguments[#taskStatusCallback] as TaskStatusCallback;
      progress =
          call.namedArguments[#taskProgressCallback] as TaskProgressCallback;
      return downloader;
    });
    when(
      () => downloader.unregisterCallbacks(
        group: any(named: 'group'),
        callback: any(named: 'callback'),
      ),
    ).thenReturn(downloader);
    when(() => downloader.start(doTrackTasks: false)).thenAnswer((_) async {});
    when(() => downloader.enqueueAll(any())).thenAnswer((call) async {
      final tasks = [...call.positionalArguments.first as Iterable<Task>];
      enqueued.addAll(tasks.cast<DownloadTask>());
      return [for (final _ in tasks) true];
    });
    when(() => downloader.allTasks(group: any(named: 'group')))
        .thenAnswer((_) async => running);
    when(() => downloader.requireWiFi(any())).thenAnswer((call) async {
      wifi.add(call.positionalArguments.first as RequireWiFi);
      return true;
    });
    when(() => downloader.cancelTasksWithIds(any())).thenAnswer((call) async {
      canceled.addAll(call.positionalArguments.first as Iterable<String>);
      return true;
    });
    transfers.events.listen(events.add);
  }

  final downloader = _Downloader();
  final tokens = _Tokens();
  final Directory root = Directory.systemTemp.createTempSync('transfers');
  final enqueued = <DownloadTask>[];
  final running = <Task>[];
  final canceled = <String>[];
  final wifi = <RequireWiFi>[];
  final events = <TransferEvent>[];
  late TaskStatusCallback status;
  late TaskProgressCallback progress;

  late final BackgroundTransfers transfers = _transfersOf('space1');

  BackgroundTransfers _transfersOf(String owner) => BackgroundTransfers(
    downloader,
    tokens,
    owner: owner,
    addressOf: (id) => Uri.parse('https://api.test/v1/streams/${id.value}'),
    folder: IncomingFolder(BaseDirectory.root, () async => root),
  );

  /// Dernière tâche demandée pour [id].
  DownloadTask taskOf(DownloadId id) =>
      enqueued.lastWhere((task) => task.url.endsWith(id.value));

  Future<void> tell(DownloadId id, TaskStatus status, {int? code}) async {
    this.status(TaskStatusUpdate(taskOf(id), status, null, null, null, code));
    await pumpEventQueue();
  }

  File received(DownloadId id) =>
      File('${root.path}/${IncomingFolder.name}/space1/${id.fileName}');
}

void main() {
  setUpAll(() {
    registerFallbackValue(const <Task>[]);
    registerFallbackValue(RequireWiFi.asSetByTask);
  });

  late _Harness h;
  setUp(() async {
    h = _Harness();
    await h.transfers.start();
  });
  tearDown(() => h.root.deleteSync(recursive: true));

  test('should ask for the audio with the token in a header only', () async {
    await h.transfers.enqueue([getLucky.id, giveLife.id]);

    final task = h.enqueued.first;
    expect(h.enqueued, hasLength(2));
    expect(task.url, 'https://api.test/v1/streams/5NV6Rdv1a3I');
    expect(task.headers, {'Authorization': 'Bearer ya29.first'});
    // Reprise après coupure, à partir de ce qui est déjà reçu.
    expect(task.allowPause, isTrue);
    expect(task.retries, greaterThan(0));
    expect(task.filename, getLucky.id.fileName);
    expect('${task.toJson()}', isNot(contains('Get Lucky')));
  });

  test('should send nothing without a valid session', () async {
    h.tokens.token = null;

    await h.transfers.enqueue([getLucky.id]);

    expect(h.enqueued, isEmpty);
  });

  test('should tell what happens to a transfer', () async {
    await h.transfers.enqueue([getLucky.id]);

    h.progress(TaskProgressUpdate(h.taskOf(getLucky.id), 0.5));
    // Valeurs spéciales du paquet : échec, nouvel essai.
    h.progress(TaskProgressUpdate(h.taskOf(getLucky.id), -4));
    await h.tell(getLucky.id, TaskStatus.running);
    await h.tell(getLucky.id, TaskStatus.complete);

    final [progress, received] = h.events;
    expect((progress as TransferProgress).fraction, 0.5);
    expect(
      File((received as TransferReceived).path).absolute.path,
      h.received(getLucky.id).absolute.path,
    );
  });

  test('should tell a lost network from a refusal', () async {
    await h.transfers.enqueue([getLucky.id]);

    h.status(
      TaskStatusUpdate(
        h.taskOf(getLucky.id),
        TaskStatus.failed,
        TaskConnectionException('timeout'),
      ),
    );
    await h.tell(getLucky.id, TaskStatus.notFound, code: 404);
    await h.tell(getLucky.id, TaskStatus.failed, code: 502);

    expect(h.events, [
      isA<TransferInterrupted>(),
      isA<TransferFailed>(),
      isA<TransferFailed>(),
    ]);
  });

  test('should postpone a transfer while YouTube blocks the server', () async {
    await h.transfers.enqueue([getLucky.id]);

    await h.tell(getLucky.id, TaskStatus.failed, code: 503);

    expect(h.events, [isA<TransferPostponed>()]);
  });

  test('should ask again once with a new token when it expired', () async {
    await h.transfers.enqueue([getLucky.id]);

    await h.tell(getLucky.id, TaskStatus.failed, code: 401);
    expect(h.tokens.rejected, ['ya29.first']);
    expect(h.enqueued.last.headers, {'Authorization': 'Bearer ya29.renewed'});
    expect(h.events, isEmpty);

    await h.tell(getLucky.id, TaskStatus.failed, code: 401);
    expect(h.enqueued, hasLength(2));
    expect(h.events, [isA<TransferFailed>()]);
  });

  test('should ignore the transfers of another account', () async {
    final other = h._transfersOf('space2');
    await other.enqueue([getLucky.id]);

    h.status(TaskStatusUpdate(h.enqueued.last, TaskStatus.complete));
    await pumpEventQueue();

    expect(h.events, isEmpty);
  });

  test('should list its own running transfers', () async {
    await h.transfers.enqueue([getLucky.id]);
    await h._transfersOf('space2').enqueue([giveLife.id]);
    h.running.addAll(h.enqueued);

    expect(await h.transfers.active(), {getLucky.id});
  });

  test('should find audio received while the app was closed', () async {
    expect(await h.transfers.receivedPathOf(getLucky.id), isNull);

    h.received(getLucky.id).createSync(recursive: true);
    expect(await h.transfers.receivedPathOf(getLucky.id), isNotNull);
  });

  test('should hold every transfer until Wi-Fi, or not', () async {
    await h.transfers.useWifiOnly(only: true);
    await h.transfers.useWifiOnly(only: false);

    // Les transferts en cours attendent aussitôt le bon réseau.
    expect(h.wifi, [RequireWiFi.forAllTasks, RequireWiFi.forNoTasks]);
  });

  test('should cancel a transfer and erase what it received', () async {
    await h.transfers.enqueue([getLucky.id]);
    h.received(getLucky.id).createSync(recursive: true);

    await h.transfers.cancel([getLucky.id]);

    expect(h.canceled, [h.enqueued.single.taskId]);
    expect(h.received(getLucky.id).existsSync(), isFalse);
  });

  test('should stop and erase every transfer when sweeping', () async {
    await h.transfers.enqueue([getLucky.id]);
    await h._transfersOf('space2').enqueue([giveLife.id]);
    h.running.addAll(h.enqueued);
    h.received(getLucky.id).createSync(recursive: true);

    await sweepTransfers(
      h.downloader,
      IncomingFolder(BaseDirectory.root, () async => h.root),
    );

    expect(h.canceled, [for (final task in h.enqueued) task.taskId]);
    expect(h.root.listSync(), isEmpty);
  });
}

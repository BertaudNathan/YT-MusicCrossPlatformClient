import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';

/// Groupe des tâches de l'app dans `background_downloader`.
const _group = 'downloads';

/// Où l'audio est reçu, en clair, avant d'être chiffré (ADR 0028) : un
/// dossier par compte sous [name], dans un dossier privé de l'app.
final class IncomingFolder {
  const new(this.base, this._path);

  /// Nom du dossier commun aux comptes.
  static const name = 'incoming_downloads';

  final BaseDirectory base;
  final Future<Directory> Function() _path;

  /// Dossier commun, qui n'existe pas toujours.
  Future<Directory> get directory async =>
      Directory('${(await _path()).path}/$name');

  /// Dossier de [owner], tel que l'attend une tâche.
  Future<String> taskDirectoryOf(String owner) async =>
      // Sans dossier de base, la tâche veut un chemin complet.
      base == BaseDirectory.root
      ? '${(await directory).path}/$owner'
      : '$name/$owner';

  /// Audio reçu de [id] pour [owner].
  Future<File> fileOf(String owner, DownloadId id) async =>
      File('${(await directory).path}/$owner/${id.fileName}');
}

/// Arrête tous les transferts et efface ce qu'ils ont reçu : à la
/// déconnexion, rien d'un compte ne reste en clair ni en route.
Future<void> sweepTransfers(
  FileDownloader downloader,
  IncomingFolder folder,
) async {
  final tasks = await downloader.allTasks(group: _group);
  await downloader.cancelTasksWithIds([for (final task in tasks) task.taskId]);
  final received = await folder.directory;
  if (received.existsSync()) await received.delete(recursive: true);
}

/// Transferts confiés à `background_downloader` : ils continuent app fermée
/// et reprennent après une coupure (ADR 0028).
///
/// Le paquet garde chaque tâche sur l'appareil, en-têtes compris : elle ne
/// porte que l'identifiant du titre et le jeton d'accès, valable une heure,
/// jamais celui de rafraîchissement. `owner` distingue les comptes de
/// l'appareil sans les nommer.
final class BackgroundTransfers implements DownloadTransfers {
  new(
    this._downloader,
    this._tokens, {
    required this._owner,
    required this._addressOf,
    required this._folder,
  });

  static const _retries = 5;
  static const _unauthorized = 401;
  static const _suspended = 503;

  final FileDownloader _downloader;
  final AccessTokenSource _tokens;
  final String _owner;
  final Uri Function(DownloadId id) _addressOf;
  final IncomingFolder _folder;
  final _events = StreamController<TransferEvent>.broadcast();

  /// Titres redemandés avec un nouveau jeton : une seule fois chacun, sauf
  /// nouvelle demande.
  final _renewed = <DownloadId>{};

  @override
  Stream<TransferEvent> get events => _events.stream;

  @override
  Future<void> start() {
    _downloader.registerCallbacks(
      group: _group,
      taskStatusCallback: _onStatusUpdate,
      taskProgressCallback: _onProgress,
    );
    // Sans le journal des tâches du paquet : l'app tient le sien, chiffré.
    return _downloader.start(doTrackTasks: false);
  }

  @override
  Future<void> enqueue(List<DownloadId> ids) async {
    _renewed.removeAll(ids);
    await _enqueue(ids, await _tokens.accessToken());
  }

  Future<bool> _enqueue(
    List<DownloadId> ids,
    Result<String, Failure> token,
  ) async {
    if (token case Success(value: final token) when ids.isNotEmpty) {
      final directory = await _folder.taskDirectoryOf(_owner);
      await _downloader.enqueueAll([
        for (final id in ids) _taskOf(id, token, directory),
      ]);
      return true;
    }
    return false;
  }

  DownloadTask _taskOf(DownloadId id, String token, String directory) =>
      DownloadTask(
        taskId: _taskIdOf(id),
        url: '${_addressOf(id)}',
        headers: {'Authorization': 'Bearer $token'},
        filename: id.fileName,
        directory: directory,
        baseDirectory: _folder.base,
        group: _group,
        updates: Updates.statusAndProgress,
        retries: _retries,
        allowPause: true,
      );

  String _taskIdOf(DownloadId id) => '$_owner.${id.value}';

  /// Titre de [task], ou `null` si elle est à un autre compte.
  DownloadId? _idOf(Task task) => task.taskId.startsWith('$_owner.')
      ? DownloadId.create(task.taskId.substring(_owner.length + 1))
            .fold((id) => id, (_) => null)
      : null;

  void _onProgress(TaskProgressUpdate update) {
    final id = _idOf(update.task);
    // Négatif : une valeur spéciale du paquet, déjà dite par l'état.
    if (id != null && update.progress >= 0) {
      _tell(TransferProgress(id, update.progress.clamp(0, 1)));
    }
  }

  void _onStatusUpdate(TaskStatusUpdate update) => unawaited(_onStatus(update));

  Future<void> _onStatus(TaskStatusUpdate update) async {
    final id = _idOf(update.task);
    if (id == null) return;
    switch (update.status) {
      case TaskStatus.complete:
        _tell(TransferReceived(id, (await _folder.fileOf(_owner, id)).path));
      case TaskStatus.notFound:
        _tell(TransferFailed(id));
      case TaskStatus.failed:
        await _onFailed(id, update);
      case TaskStatus.enqueued ||
          TaskStatus.running ||
          TaskStatus.canceled ||
          TaskStatus.waitingToRetry ||
          TaskStatus.paused:
        return;
    }
  }

  Future<void> _onFailed(DownloadId id, TaskStatusUpdate update) async {
    if (_codeOf(update) == _unauthorized && _renewed.add(id)) {
      final used = update.task.headers['Authorization'] ?? '';
      final token = await _tokens.renewAfterRejection(used.split(' ').last);
      // Sans nouveau jeton (réseau perdu, session expirée), plus tard.
      if (!await _enqueue([id], token)) _tell(TransferInterrupted(id));
      return;
    }
    if (_codeOf(update) == _suspended) return _tell(TransferPostponed(id));
    final lost =
        update.exception is TaskConnectionException ||
        update.exception is TaskResumeException;
    _tell(lost ? TransferInterrupted(id) : TransferFailed(id));
  }

  static int? _codeOf(TaskStatusUpdate update) => switch (update.exception) {
    TaskHttpException(:final httpResponseCode) => httpResponseCode,
    _ => update.responseStatusCode,
  };

  void _tell(TransferEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  @override
  Future<void> useWifiOnly({required bool only}) =>
      // Réglage global du paquet, gardé par le système : seule l'app y a des
      // tâches. Android et iOS l'appliquent, le desktop l'ignore.
      _downloader.requireWiFi(
        only ? RequireWiFi.forAllTasks : RequireWiFi.forNoTasks,
      );

  @override
  Future<Set<DownloadId>> active() async => {
    for (final task in await _downloader.allTasks(group: _group)) ?_idOf(task),
  };

  @override
  Future<String?> receivedPathOf(DownloadId id) async {
    final file = await _folder.fileOf(_owner, id);
    return file.existsSync() ? file.path : null;
  }

  @override
  Future<void> cancel(Iterable<DownloadId> ids) async {
    await _downloader.cancelTasksWithIds([for (final id in ids) _taskIdOf(id)]);
    for (final id in ids) {
      final file = await _folder.fileOf(_owner, id);
      if (file.existsSync()) await file.delete();
    }
  }

  @override
  Future<void> close() async {
    // Seulement les siens : l'espace suivant a pu déjà s'abonner.
    _downloader
      ..unregisterCallbacks(group: _group, callback: _onStatusUpdate)
      ..unregisterCallbacks(group: _group, callback: _onProgress);
    await _events.close();
  }
}

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/stats/application/export_listening.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/infrastructure/file_picker_saver.dart';
import 'package:ytmusic_client/features/stats/infrastructure/listening_export_files.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Fenêtre d'enregistrement du système ; remplacée dans les tests.
final exportFileSaverProvider = Provider<ExportFileSaver>(
  (ref) => const FilePickerSaver(),
);

/// Région de l'appareil (« fr-FR », « fr_FR.UTF-8 »), que suivent les
/// tableurs ; la langue de l'app peut être différente.
final deviceRegionProvider = Provider<String>((ref) => Platform.localeName);

/// Export des données d'écoute du compte connecté (US-PRIVACY-03).
final Provider<ExportListening> exportListeningProvider =
    Provider.autoDispose<ExportListening>(
      (ref) => ExportListening(
        ref.watch(listeningStoreProvider),
        ListeningExportFiles(
          separator: csvSeparatorOf(ref.watch(deviceRegionProvider)),
        ),
        ref.watch(exportFileSaverProvider),
        clock: ref.watch(clockProvider),
      ),
    );

/// Un tableur français attend « ; » : la virgule y sert aux décimales. Une
/// [region] inconnue garde la virgule.
String csvSeparatorOf(String region) {
  final name = region.split(RegExp('[.@]')).first.replaceAll('-', '_');
  final known = [
    name,
    name.split('_').first,
  ].where(NumberFormat.localeExists).firstOrNull;
  final symbols = NumberFormat.decimalPattern(known ?? 'en').symbols;
  return symbols.DECIMAL_SEP == ',' ? ';' : ',';
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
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

/// Export des données d'écoute du compte connecté (US-PRIVACY-03), pour les
/// tableurs de la langue donnée.
final ProviderFamily<ExportListening, String> exportListeningProvider = Provider
    .autoDispose
    .family<ExportListening, String>(
      (ref, locale) => ExportListening(
        ref.watch(listeningStoreProvider),
        ListeningExportFiles(separator: csvSeparatorOf(locale)),
        ref.watch(exportFileSaverProvider),
        clock: ref.watch(clockProvider),
      ),
    );

/// Un tableur français attend « ; » : la virgule y sert aux décimales.
String csvSeparatorOf(String locale) =>
    NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP == ',' ? ';' : ',';

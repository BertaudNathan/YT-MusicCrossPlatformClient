import Flutter
import UIKit
import UserNotifications
import background_downloader

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeAccountSpacesFromBackup()
    // Notification d'avancement des téléchargements, touchée app ouverte ou
    // fermée (ADR 0030).
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  // Téléchargements finis app fermée (ADR 0028).
  override func application(
    _ application: UIApplication,
    handleEventsForBackgroundURLSession identifier: String,
    completionHandler: @escaping () -> Void
  ) {
    BDPlugin.handleEventsForBackgroundURLSession(
      identifier: identifier, completionHandler: completionHandler)
  }

  // Bases et titres téléchargés des comptes : jamais dans iCloud (offline.md).
  // Le dossier est créé ici pour être exclu avant d'avoir un contenu.
  private func excludeAccountSpacesFromBackup() {
    let files = FileManager.default
    guard
      var spaces = files.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        .first?.appendingPathComponent("spaces", isDirectory: true)
    else { return }
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try? files.createDirectory(at: spaces, withIntermediateDirectories: true)
    try? spaces.setResourceValues(values)
  }
}

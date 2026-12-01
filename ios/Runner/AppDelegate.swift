import Flutter
import UIKit
import WidgetKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let WIDGET_CHANNEL = "org.noor.noor/widget_sync"
  private let BACKUP_CHANNEL = "org.noor.noor/backup_saf"
  private let APP_GROUP_SUITE = "group.org.noor.noor"
  private var documentPickerHandler: BackupDocumentPickerHandler?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller = window?.rootViewController as? FlutterViewController
    if let messenger = controller?.binaryMessenger {
      // 1. Home-screen WidgetKit sync channel
      let widgetChannel = FlutterMethodChannel(name: WIDGET_CHANNEL, binaryMessenger: messenger)
      widgetChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
        guard let self = self else { return }
        if call.method == "syncPrayerWidgetData" {
          if let args = call.arguments as? [String: Any] {
            let sharedDefaults = UserDefaults(suiteName: self.APP_GROUP_SUITE)
            if let title = args["prayerTitle"] as? String {
              sharedDefaults?.set(title, forKey: "widget_prayer_title")
            }
            if let time = args["prayerTime"] as? String {
              sharedDefaults?.set(time, forKey: "widget_prayer_time")
            }
            if let hijri = args["hijriDate"] as? String {
              sharedDefaults?.set(hijri, forKey: "widget_hijri_date")
            }
            sharedDefaults?.synchronize()

            if #available(iOS 14.0, *) {
              WidgetCenter.shared.reloadAllTimelines()
            }
            result(true)
          } else {
            result(FlutterError(code: "INVALID_ARGS", message: "Arguments must be a Map", details: nil))
          }
        } else {
          result(FlutterMethodNotImplemented)
        }
      }

      // 2. Cross-platform portable document export & import channel (WP-1.3)
      // Uses UIDocumentPickerViewController: 100% private, zero broad storage permissions
      let backupChannel = FlutterMethodChannel(name: BACKUP_CHANNEL, binaryMessenger: messenger)
      self.documentPickerHandler = BackupDocumentPickerHandler()

      backupChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
        guard let self = self, let handler = self.documentPickerHandler, let rootVC = controller else {
          result(FlutterError(code: "UNAVAILABLE", message: "Controller unavailable", details: nil))
          return
        }

        if call.method == "saveBackupDocument" {
          guard let args = call.arguments as? [String: Any],
                let fileName = args["fileName"] as? String,
                let content = args["content"] as? String else {
            result(FlutterError(code: "INVALID_ARGS", message: "fileName and content required", details: nil))
            return
          }
          handler.exportDocument(content: content, fileName: fileName, presentingController: rootVC, result: result)
        } else if call.method == "openBackupDocument" {
          handler.pickDocument(presentingController: rootVC, result: result)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

/// Delegate handling native iOS document export and selection without broad permissions.
class BackupDocumentPickerHandler: NSObject, UIDocumentPickerDelegate {
  private var pendingResult: FlutterResult?
  private var isImport: Bool = false

  func exportDocument(content: String, fileName: String, presentingController: UIViewController, result: @escaping FlutterResult) {
    self.pendingResult = result
    self.isImport = false

    let tempDir = FileManager.default.temporaryDirectory
    let fileURL = tempDir.appendingPathComponent(fileName)

    do {
      try content.write(to: fileURL, atomically: true, encoding: .utf8)
      let picker: UIDocumentPickerViewController
      if #available(iOS 14.0, *) {
        picker = UIDocumentPickerViewController(forExporting: [fileURL], asCopy: true)
      } else {
        picker = UIDocumentPickerViewController(url: fileURL, in: .moveToService)
      }
      picker.delegate = self
      picker.modalPresentationStyle = .formSheet
      presentingController.present(picker, animated: true, completion: nil)
    } catch {
      result(FlutterError(code: "WRITE_ERROR", message: "Failed to stage backup file: \(error.localizedDescription)", details: nil))
      self.pendingResult = nil
    }
  }

  func pickDocument(presentingController: UIViewController, result: @escaping FlutterResult) {
    self.pendingResult = result
    self.isImport = true

    let picker: UIDocumentPickerViewController
    if #available(iOS 14.0, *) {
      picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.json], asCopy: true)
    } else {
      picker = UIDocumentPickerViewController(documentTypes: ["public.json"], in: .import)
    }
    picker.delegate = self
    picker.allowsMultipleSelection = false
    picker.modalPresentationStyle = .formSheet
    presentingController.present(picker, animated: true, completion: nil)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let result = pendingResult else { return }
    pendingResult = nil

    guard let url = urls.first else {
      result(nil)
      return
    }

    if isImport {
      let shouldStopAccessing = url.startAccessingSecurityScopedResource()
      defer {
        if shouldStopAccessing {
          url.stopAccessingSecurityScopedResource()
        }
      }
      do {
        let content = try String(contentsOf: url, encoding: .utf8)
        result(content)
      } catch {
        result(FlutterError(code: "READ_ERROR", message: "Failed to read picked backup document: \(error.localizedDescription)", details: nil))
      }
    } else {
      result(url.path)
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    guard let result = pendingResult else { return }
    pendingResult = nil
    result(nil)
  }
}

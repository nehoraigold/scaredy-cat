import Flutter
import MetricKit

/// Tells Dart about the crashes that closed earlier runs of the app, when
/// MetricKit delivers them. It never reads a crash's exception or termination
/// reason or its memory details, which can hold personal data.
///
/// The names and keys must match crash_channel.dart and
/// native_crash_report_builder.dart.
final class CrashReporter: NSObject, MXMetricManagerSubscriber {
  private let channel: FlutterMethodChannel
  private var isStarted = false

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "scaredycat/crashes", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "start" else { return result(FlutterMethodNotImplemented) }
      self?.start()
      result(nil)
    }
  }

  private func start() {
    guard !isStarted else { return }
    isStarted = true
    MXMetricManager.shared.add(self)
  }

  // MetricKit calls this on a background thread, and a channel works only on
  // the main one.
  func didReceive(_ payloads: [MXDiagnosticPayload]) {
    let crashes = payloads.flatMap { payload in
      (payload.crashDiagnostics ?? []).map { Self.values(of: $0, since: payload.timeStampBegin) }
    }
    DispatchQueue.main.async {
      for crash in crashes {
        self.channel.invokeMethod("crash", arguments: crash)
      }
    }
  }

  private static func values(of crash: MXCrashDiagnostic, since start: Date) -> [String: Any] {
    var values: [String: Any] = [
      "time": Int(start.timeIntervalSince1970 * 1000),
      "version": crash.applicationVersion,
      "build": crash.metaData.applicationBuildVersion,
    ]
    values["signal"] = crash.signal
    values["callStack"] = String(
      data: crash.callStackTree.jsonRepresentation(), encoding: .utf8)
    return values
  }
}

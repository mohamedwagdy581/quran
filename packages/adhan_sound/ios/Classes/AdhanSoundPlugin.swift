import AVFoundation
import Flutter
import UIKit
import UniformTypeIdentifiers

/// iOS plays a custom notification sound only from the app bundle or
/// Library/Sounds, in caf/wav/aiff, and for at most 30 s; so the start of the
/// picked file is converted to a short mono caf there.
public class AdhanSoundPlugin: NSObject, FlutterPlugin, UIDocumentPickerDelegate {
  private static let maxSeconds = 29.0
  private static let fadeSeconds = 1.5
  private static let sampleRate = 22_050.0

  private var pending: FlutterResult?

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "warif/adhan_sound", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(AdhanSoundPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let sound = (call.arguments as? [String: Any])?["sound"] as? String ?? ""
    switch call.method {
    case "isSupported":
      result(true)
    case "pick":
      pick(result)
    case "exists":
      result(!sound.isEmpty && FileManager.default.fileExists(atPath: Self.file(sound).path))
    case "delete":
      if !sound.isEmpty { try? FileManager.default.removeItem(at: Self.file(sound)) }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static func file(_ name: String) -> URL {
    FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("Sounds", isDirectory: true)
      .appendingPathComponent((name as NSString).lastPathComponent)
  }

  private func pick(_ result: @escaping FlutterResult) {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
    guard var top = window?.rootViewController else {
      result(FlutterError(code: "unsupported", message: nil, details: nil))
      return
    }
    while let next = top.presentedViewController { top = next }
    pending?(nil)
    pending = result
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.audio], asCopy: true)
    picker.delegate = self
    top.present(picker, animated: true)
  }

  public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    pending?(nil)
    pending = nil
  }

  public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let result = pending else { return }
    pending = nil
    guard let source = urls.first else {
      result(nil)
      return
    }
    DispatchQueue.global(qos: .userInitiated).async {
      let name = "adhan-\(Int(Date().timeIntervalSince1970)).caf"
      let target = Self.file(name)
      do {
        try FileManager.default.createDirectory(
          at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Self.convert(source, to: target)
        try? FileManager.default.removeItem(at: source)  // our temporary copy
        let picked = ["sound": name, "name": source.deletingPathExtension().lastPathComponent]
        DispatchQueue.main.async { result(picked) }
      } catch {
        try? FileManager.default.removeItem(at: target)
        DispatchQueue.main.async {
          result(FlutterError(code: "bad_file", message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  static func convert(_ source: URL, to target: URL) throws {
    let input = try AVAudioFile(forReading: source)
    let output = try AVAudioFile(
      forWriting: target,
      settings: [
        AVFormatIDKey: kAudioFormatLinearPCM,
        AVSampleRateKey: sampleRate,
        AVNumberOfChannelsKey: 1,
        AVLinearPCMBitDepthKey: 16,
        AVLinearPCMIsFloatKey: false,
        AVLinearPCMIsBigEndianKey: false,
      ])
    let bad = NSError(domain: "adhan_sound", code: 1)
    guard let converter = AVAudioConverter(from: input.processingFormat, to: output.processingFormat) else {
      throw bad
    }
    let limit = AVAudioFramePosition(maxSeconds * sampleRate)
    let fade = AVAudioFramePosition(fadeSeconds * sampleRate)
    let cut = Double(input.length) / input.processingFormat.sampleRate > maxSeconds
    var written: AVAudioFramePosition = 0

    while written < limit {
      let room = AVAudioFrameCount(min(8192, limit - written))
      guard let out = AVAudioPCMBuffer(pcmFormat: output.processingFormat, frameCapacity: room) else { throw bad }
      var readError: Error?
      var convertError: NSError?
      let status = converter.convert(to: out, error: &convertError) { count, state in
        guard input.framePosition < input.length,
          let chunk = AVAudioPCMBuffer(pcmFormat: input.processingFormat, frameCapacity: count)
        else {
          state.pointee = .endOfStream
          return nil
        }
        do {
          try input.read(into: chunk, frameCount: count)
        } catch {
          readError = error
        }
        guard readError == nil, chunk.frameLength > 0 else {
          state.pointee = .endOfStream
          return nil
        }
        state.pointee = .haveData
        return chunk
      }
      if let error = readError ?? convertError { throw error }
      if out.frameLength == 0 { break }
      if cut, let samples = out.floatChannelData?[0] {
        for i in 0..<Int(out.frameLength) {
          let left = limit - written - AVAudioFramePosition(i)
          if left < fade { samples[i] *= Float(left) / Float(fade) }
        }
      }
      try output.write(from: out)
      written += AVAudioFramePosition(out.frameLength)
      if status == .endOfStream { break }
    }
    if written == 0 { throw bad }
  }
}

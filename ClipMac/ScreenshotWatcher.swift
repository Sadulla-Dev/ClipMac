import AppKit
import Defaults
import UniformTypeIdentifiers

// Watches the folder macOS saves screenshots to (Desktop by default) and puts every
// new screenshot on the clipboard, so it lands in ClipMac history like on Windows.
@MainActor
final class ScreenshotWatcher {
  static let shared = ScreenshotWatcher()

  private var source: DispatchSourceFileSystemObject?
  private var knownFiles = Set<String>()
  private var folder: URL?

  func start() {
    stop()
    guard Defaults[.captureScreenshotFiles] else { return }

    let folder = Self.screenshotFolder()
    let descriptor = open(folder.path, O_EVTONLY)
    guard descriptor >= 0 else {
      NSLog("ScreenshotWatcher: cannot watch \(folder.path)")
      return
    }

    self.folder = folder
    knownFiles = Set(listFiles(in: folder))

    let source = DispatchSource.makeFileSystemObjectSource(
      fileDescriptor: descriptor,
      eventMask: .write,
      queue: .main
    )
    source.setEventHandler { [weak self] in
      MainActor.assumeIsolated {
        self?.scheduleScan()
      }
    }
    source.setCancelHandler {
      close(descriptor)
    }
    self.source = source
    source.resume()
  }

  func stop() {
    source?.cancel()
    source = nil
  }

  private func scheduleScan() {
    // Give screencapture a moment to finish writing the file.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
      MainActor.assumeIsolated {
        self?.scan()
      }
    }
  }

  private func scan() {
    guard let folder else { return }

    let files = listFiles(in: folder)
    let newFiles = files.filter { !knownFiles.contains($0) }
    knownFiles = Set(files)

    let screenshots = newFiles
      .map { folder.appending(path: $0) }
      .filter(isScreenshot)
    guard let latest = screenshots.max(by: { creationDate($0) < creationDate($1) }) else { return }

    copyToClipboard(latest)
  }

  private func listFiles(in folder: URL) -> [String] {
    let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
    return names.filter { !$0.hasPrefix(".") }
  }

  private func isScreenshot(_ url: URL) -> Bool {
    guard let type = UTType(filenameExtension: url.pathExtension), type.conforms(to: .image) else {
      return false
    }
    // screencapture tags its files with this attribute, whatever the file name or language.
    let size = getxattr(url.path, "com.apple.metadata:kMDItemIsScreenCapture", nil, 0, 0, 0)
    return size > 0
  }

  private func creationDate(_ url: URL) -> Date {
    let values = try? url.resourceValues(forKeys: [.creationDateKey])
    return values?.creationDate ?? .distantPast
  }

  private func copyToClipboard(_ url: URL) {
    guard let image = NSImage(contentsOf: url) else { return }

    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    pasteboard.writeObjects([image])
  }

  static func screenshotFolder() -> URL {
    let home = realHomeDirectory()
    let location = UserDefaults(suiteName: "com.apple.screencapture")?.string(forKey: "location")
    if let location, !location.isEmpty {
      let expanded = location.hasPrefix("~")
        ? home.path + location.dropFirst()
        : location
      var isDirectory: ObjCBool = false
      if FileManager.default.fileExists(atPath: expanded, isDirectory: &isDirectory), isDirectory.boolValue {
        return URL(filePath: expanded, directoryHint: .isDirectory)
      }
    }
    return home.appending(path: "Desktop", directoryHint: .isDirectory)
  }

  // Inside the sandbox NSHomeDirectory() points at the app container.
  private static func realHomeDirectory() -> URL {
    if let entry = getpwuid(getuid()), let dir = entry.pointee.pw_dir {
      return URL(filePath: String(cString: dir), directoryHint: .isDirectory)
    }
    return URL(filePath: NSHomeDirectory(), directoryHint: .isDirectory)
  }
}

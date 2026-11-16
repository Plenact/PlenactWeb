import AVFoundation
import Foundation
import ImageIO
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let source = root.deletingLastPathComponent().appendingPathComponent("Plenact Demo.mov")
let output = root.appendingPathComponent("assets/video/plenact-app-demo.mp4")
let poster = root.appendingPathComponent("assets/images/app-demo-poster.png")

do {
    guard FileManager.default.fileExists(atPath: source.path) else {
        throw NSError(domain: "PlenactDemo", code: 1, userInfo: [
            NSLocalizedDescriptionKey: "Missing original recording at \(source.path)"
        ])
    }
    if FileManager.default.fileExists(atPath: output.path) {
        guard CommandLine.arguments.contains("--replace") else {
            throw NSError(domain: "PlenactDemo", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Output already exists; pass --replace to regenerate the MP4"
            ])
        }
        try FileManager.default.removeItem(at: output)
    }
    let asset = AVURLAsset(url: source)
    guard let exporter = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough) else {
        throw NSError(domain: "PlenactDemo", code: 3, userInfo: [
            NSLocalizedDescriptionKey: "Cannot export the original recording without re-encoding"
        ])
    }
    exporter.shouldOptimizeForNetworkUse = true
    try await exporter.export(to: output, as: .mp4)

    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    generator.requestedTimeToleranceBefore = .zero
    generator.requestedTimeToleranceAfter = .zero
    let frame = try await generator.image(at: CMTime(seconds: 0, preferredTimescale: 600))
    guard let destination = CGImageDestinationCreateWithURL(poster as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "PlenactDemo", code: 4, userInfo: [
            NSLocalizedDescriptionKey: "Cannot create the demo poster image"
        ])
    }
    CGImageDestinationAddImage(destination, frame.image, nil)
    guard CGImageDestinationFinalize(destination) else {
        throw NSError(domain: "PlenactDemo", code: 5, userInfo: [
            NSLocalizedDescriptionKey: "Cannot save the demo poster image"
        ])
    }
    print("Exported full-length MP4 without re-encoding and saved the opening-frame poster")
} catch {
    fputs("App demo preparation failed: \(error.localizedDescription)\n", stderr)
    exit(EXIT_FAILURE)
}

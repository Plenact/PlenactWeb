import AVFoundation
import CoreGraphics
import CoreText
import CoreVideo
import Foundation
import ImageIO

private let width = 1280
private let height = 720
private let framesPerSecond: Int32 = 30
private let secondsPerSlide = 10
private let slideCount = 12

private let ink = CGColor(red: 24 / 255, green: 49 / 255, blue: 61 / 255, alpha: 1)
private let muted = CGColor(red: 88 / 255, green: 108 / 255, blue: 114 / 255, alpha: 1)
private let paper = CGColor(red: 248 / 255, green: 247 / 255, blue: 242 / 255, alpha: 1)
private let teal = CGColor(red: 57 / 255, green: 122 / 255, blue: 114 / 255, alpha: 1)
private let coral = CGColor(red: 215 / 255, green: 121 / 255, blue: 93 / 255, alpha: 1)
private let paleGreen = CGColor(red: 233 / 255, green: 239 / 255, blue: 235 / 255, alpha: 1)
private let white = CGColor(gray: 1, alpha: 1)

private let root = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
private let outputURL = root.appendingPathComponent("assets/video/plenact-walkthrough.mp4")

private func loadImage(_ name: String) throws -> CGImage {
    let url = root.appendingPathComponent("assets/images/\(name)")
    guard
        let source = CGImageSourceCreateWithURL(url as CFURL, nil),
        let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else {
        throw NSError(domain: "PlenactWalkthrough", code: 1, userInfo: [
            NSLocalizedDescriptionKey: "Could not load screenshot at \(url.path)"
        ])
    }
    return image
}

private func font(_ name: String, _ size: CGFloat) -> CTFont {
    CTFontCreateWithName(name as CFString, size, nil)
}

private func text(
    _ value: String,
    at point: CGPoint,
    context: CGContext,
    size: CGFloat,
    color: CGColor,
    family: String = "HelveticaNeue"
) {
    let attributed = NSMutableAttributedString(string: value)
    let range = NSRange(location: 0, length: attributed.length)
    attributed.addAttribute(
        NSAttributedString.Key(kCTFontAttributeName as String),
        value: font(family, size),
        range: range
    )
    attributed.addAttribute(
        NSAttributedString.Key(kCTForegroundColorAttributeName as String),
        value: color,
        range: range
    )
    context.textPosition = point
    CTLineDraw(CTLineCreateWithAttributedString(attributed), context)
}

private func roundedRect(
    _ rect: CGRect,
    radius: CGFloat,
    color: CGColor,
    context: CGContext
) {
    context.setFillColor(color)
    context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
    context.fillPath()
}

private func drawImage(_ image: CGImage, in rect: CGRect, context: CGContext) {
    context.draw(image, in: rect)
}

private func drawPhone(_ image: CGImage, context: CGContext) {
    let frame = CGRect(x: 875, y: 32, width: 300, height: 656)
    roundedRect(frame, radius: 42, color: ink, context: context)
    roundedRect(frame.insetBy(dx: 7, dy: 7), radius: 36, color: white, context: context)
    drawImage(image, in: frame.insetBy(dx: 13, dy: 13), context: context)
}

private func drawCoverPreview(_ image: CGImage, context: CGContext) {
    let frame = CGRect(x: 610, y: 156, width: 590, height: 408)
    roundedRect(frame, radius: 20, color: white, context: context)
    let imageHeight = frame.width * CGFloat(image.height) / CGFloat(image.width)
    drawImage(
        image,
        in: CGRect(x: frame.minX + 9, y: frame.maxY - imageHeight - 9,
                   width: frame.width - 18, height: imageHeight - 18),
        context: context
    )
}

private func background(_ context: CGContext) {
    context.setFillColor(paper)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    context.setFillColor(paleGreen)
    context.fillEllipse(in: CGRect(x: 865, y: 115, width: 500, height: 500))
}

private func drawSlide(_ index: Int, context: CGContext, note: CGImage, covers: CGImage) {
    background(context)

    func copy(_ title: [String], _ body: [String], _ detail: [String] = []) {
        for (line, value) in title.enumerated() {
            text(value, at: CGPoint(x: 82, y: 485 - CGFloat(line) * 65),
                 context: context, size: 55, color: ink, family: "Georgia")
        }
        for (line, value) in body.enumerated() {
            text(value, at: CGPoint(x: 86, y: 315 - CGFloat(line) * 33),
                 context: context, size: 22, color: muted)
        }
        for (line, value) in detail.enumerated() {
            text(value, at: CGPoint(x: 86, y: 170 - CGFloat(line) * 28),
                 context: context, size: 18, color: muted)
        }
    }

    func illustration(_ title: String, _ rows: [String], actions: Bool = false) {
        roundedRect(CGRect(x: 635, y: 145, width: 565, height: 440),
                    radius: 24, color: white, context: context)
        text(title, at: CGPoint(x: 668, y: 526), context: context,
             size: 28, color: ink, family: "Georgia")
        for (line, value) in rows.enumerated() {
            let y = 455 - CGFloat(line) * 78
            roundedRect(CGRect(x: 661, y: y - 20, width: 513, height: 60),
                        radius: 12, color: paleGreen, context: context)
            if actions {
                context.setStrokeColor(teal)
                context.setLineWidth(2)
                context.stroke(CGRect(x: 680, y: y, width: 17, height: 17))
            }
            text(value, at: CGPoint(x: actions ? 712 : 680, y: y),
                 context: context, size: 21, color: ink)
        }
        text("Planning illustration · Example content",
             at: CGPoint(x: 661, y: 168), context: context, size: 15, color: muted)
    }

    switch index {
    case 0:
        text("Make a little room", at: CGPoint(x: 82, y: 470),
             context: context, size: 72, color: ink, family: "Georgia")
        text("for what matters", at: CGPoint(x: 82, y: 390),
             context: context, size: 72, color: ink, family: "Georgia")
        text("From a family adventure to the next small action",
             at: CGPoint(x: 86, y: 290), context: context, size: 27, color: muted)
        context.setFillColor(coral)
        context.fillEllipse(in: CGRect(x: 85, y: 120, width: 12, height: 12))
        text("A two-minute visual tour · Fictional example content",
             at: CGPoint(x: 108, y: 120), context: context, size: 18, color: muted)
    case 1:
        copy(["Start with", "an idea"],
             ["A weekend outdoors with the kids", "A little space to explore together"],
             ["Capture the thought while it is fresh", "The details can grow with the plan"])
        drawPhone(note, context: context)
    case 2:
        copy(["Keep the", "context close"],
             ["A Note holds the idea and its details", "An attachment keeps a visual nearby"],
             ["This family plan includes a camping image", "The thought and its reference stay together"])
        drawPhone(note, context: context)
    case 3:
        copy(["Give ideas", "a clear home"],
             ["Lists organize related activities", "Boards bring several Lists together"],
             ["A personal List might be Family adventures", "Keep related plans in a place that makes sense"])
        illustration("Family adventures", [
            "Plan Vacation with Kids",
            "Try a new walking trail",
            "Spend an afternoon by the lake"
        ])
    case 4:
        copy(["Make spaces", "recognizable"],
             ["Built-in illustrations add a visual cue", "Choose artwork that fits the activity"],
             ["A tent for a camping plan", "A book for learning or a bicycle for a ride"])
        drawCoverPreview(covers, context: context)
    case 5:
        let cards: [(CGFloat, CGColor, String, String)] = [
            (86, paleGreen, "Lists", "organize"),
            (474, CGColor(red: 1, green: 0.93, blue: 0.82, alpha: 1), "Cards", "describe activities"),
            (862, CGColor(red: 0.98, green: 0.88, blue: 0.83, alpha: 1), "Checklist items", "express actions")
        ]
        text("Three pieces · One clear structure", at: CGPoint(x: 82, y: 548),
             context: context, size: 47, color: ink, family: "Georgia")
        for (x, fill, title, subtitle) in cards {
            roundedRect(CGRect(x: x, y: 250, width: 332, height: 220),
                        radius: 22, color: fill, context: context)
            text(title, at: CGPoint(x: x + 27, y: 374), context: context,
                 size: title.count > 10 ? 28 : 37, color: ink, family: "Georgia")
            text(subtitle, at: CGPoint(x: x + 27, y: 322), context: context,
                 size: 21, color: muted)
        }
        text("One connected structure, from the big picture to the next small step",
             at: CGPoint(x: 86, y: 165), context: context, size: 21, color: muted)
    case 6:
        copy(["Make the next", "step clear"],
             ["A Card describes the activity", "Checklist items express its actions"],
             ["Start with a few manageable steps", "Keep each action connected to its activity"])
        illustration("Prepare for the camping weekend", [
            "Choose a campsite",
            "Pack the essentials",
            "Let each child pick an adventure"
        ], actions: true)
    case 7:
        copy(["Today in focus", "Week in view"],
             ["Use Today to focus on the day", "Use Week to see the surrounding plan"],
             ["These views use the same Board records", "A different perspective, not duplicate work"])
        illustration("Two perspectives on a plan", [
            "Today · Focus on the current day",
            "Week · See the wider plan",
            "Same underlying Board records"
        ])
    case 8:
        copy(["Find what", "you kept"],
             ["Search helps you return to an idea", "Saved brings retained content into view"],
             ["Bookmarks keep useful Cards close", "Archives retain work for later restoration"])
        illustration("Return to your work", [
            "Search · Find a collection or Card",
            "Saved · Revisit bookmarked content",
            "Archives · Discover and restore"
        ])
    case 9:
        copy(["Personal plans", "stay local"],
             ["Boards are stored on the device", "Personal collections are not synchronized"],
             ["No production accounts in this prototype", "Local archives retain work but are not backups"])
        illustration("Local-first planning", [
            "Week · Its own local store",
            "Library · Personal local collections",
            "This tour · Fictional example content"
        ])
    case 10:
        copy(["Built with", "care"],
             ["Native iOS screens built with SwiftUI", "Thoughtful rules behind each interaction"],
             ["Clear state ownership and stable IDs", "Focused tests around existing work"])
        illustration("Engineering habits across disciplines", [
            "Understand who owns each record",
            "Preserve data and attachment references",
            "Test behavior and failure paths"
        ])
    default:
        text("Small, careful", at: CGPoint(x: 82, y: 414),
             context: context, size: 68, color: ink, family: "Georgia")
        text("steps", at: CGPoint(x: 82, y: 340),
             context: context, size: 68, color: ink, family: "Georgia")
        text("A local-first planning app, built as a personal iOS project",
             at: CGPoint(x: 86, y: 245), context: context, size: 21, color: muted)
        roundedRect(CGRect(x: 86, y: 128, width: 225, height: 4),
                    radius: 2, color: coral, context: context)
        text("Plenact · A prototype taking shape · Fictional example content",
             at: CGPoint(x: 86, y: 92), context: context, size: 17, color: muted)
    }
}

private func makeFrame(_ index: Int, note: CGImage, covers: CGImage) throws -> CVPixelBuffer {
    var optionalBuffer: CVPixelBuffer?
    let attributes: [String: Any] = [
        kCVPixelBufferCGImageCompatibilityKey as String: true,
        kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
        kCVPixelBufferWidthKey as String: width,
        kCVPixelBufferHeightKey as String: height
    ]
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height,
                                     kCVPixelFormatType_32ARGB, attributes as CFDictionary,
                                     &optionalBuffer)
    guard status == kCVReturnSuccess, let buffer = optionalBuffer else {
        throw NSError(domain: "PlenactWalkthrough", code: 2, userInfo: [
            NSLocalizedDescriptionKey: "Could not allocate a video frame (\(status))"
        ])
    }

    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

    guard let address = CVPixelBufferGetBaseAddress(buffer) else {
        throw NSError(domain: "PlenactWalkthrough", code: 3, userInfo: [
            NSLocalizedDescriptionKey: "Video frame has no pixel storage"
        ])
    }
    let bitmapInfo = CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.noneSkipFirst.rawValue
    guard let context = CGContext(data: address, width: width, height: height,
                                  bitsPerComponent: 8,
                                  bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: bitmapInfo)
    else {
        throw NSError(domain: "PlenactWalkthrough", code: 4, userInfo: [
            NSLocalizedDescriptionKey: "Could not create a graphics context for the video"
        ])
    }

    drawSlide(index, context: context, note: note, covers: covers)
    return buffer
}

private func createVideo() throws {
    if FileManager.default.fileExists(atPath: outputURL.path) {
        guard CommandLine.arguments.contains("--replace") else {
            throw NSError(domain: "PlenactWalkthrough", code: 5, userInfo: [
                NSLocalizedDescriptionKey: "Output already exists; pass --replace to regenerate \(outputURL.path)."
            ])
        }
        try FileManager.default.removeItem(at: outputURL)
    }

    let note = try loadImage("note-editor-example.png")
    let covers = try loadImage("cover-library-example.png")
    let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
    let settings: [String: Any] = [
        AVVideoCodecKey: AVVideoCodecType.h264,
        AVVideoWidthKey: width,
        AVVideoHeightKey: height,
        AVVideoCompressionPropertiesKey: [
            AVVideoAverageBitRateKey: 3_500_000,
            AVVideoExpectedSourceFrameRateKey: framesPerSecond,
            AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
        ]
    ]
    let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
    input.expectsMediaDataInRealTime = false
    writer.shouldOptimizeForNetworkUse = true
    let adaptor = AVAssetWriterInputPixelBufferAdaptor(
        assetWriterInput: input,
        sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ]
    )

    guard writer.canAdd(input) else {
        throw NSError(domain: "PlenactWalkthrough", code: 6, userInfo: [
            NSLocalizedDescriptionKey: "The video writer cannot accept an H.264 video stream."
        ])
    }
    writer.add(input)
    guard writer.startWriting() else {
        throw writer.error ?? NSError(domain: "PlenactWalkthrough", code: 7, userInfo: [
            NSLocalizedDescriptionKey: "Could not start writing the walkthrough."
        ])
    }
    writer.startSession(atSourceTime: .zero)

    let frameCount = slideCount * secondsPerSlide * Int(framesPerSecond)
    var currentSlide = -1
    var slideBuffer: CVPixelBuffer?
    for frame in 0..<frameCount {
        while !input.isReadyForMoreMediaData {
            guard writer.status == .writing else {
                throw writer.error ?? NSError(domain: "PlenactWalkthrough", code: 10, userInfo: [
                    NSLocalizedDescriptionKey: "Video writer stopped while waiting for frame \(frame)"
                ])
            }
            Thread.sleep(forTimeInterval: 0.002)
        }
        let slide = frame / (secondsPerSlide * Int(framesPerSecond))
        if slide != currentSlide {
            slideBuffer = try makeFrame(slide, note: note, covers: covers)
            currentSlide = slide
        }
        guard let buffer = slideBuffer else {
            throw NSError(domain: "PlenactWalkthrough", code: 11, userInfo: [
                NSLocalizedDescriptionKey: "No rendered image for slide \(slide)"
            ])
        }
        let time = CMTime(value: Int64(frame), timescale: framesPerSecond)
        guard adaptor.append(buffer, withPresentationTime: time) else {
            throw writer.error ?? NSError(domain: "PlenactWalkthrough", code: 8, userInfo: [
                NSLocalizedDescriptionKey: "Could not append video frame \(frame)."
            ])
        }
    }

    input.markAsFinished()
    let completion = DispatchSemaphore(value: 0)
    writer.finishWriting { completion.signal() }
    completion.wait()
    guard writer.status == .completed else {
        throw writer.error ?? NSError(domain: "PlenactWalkthrough", code: 9, userInfo: [
            NSLocalizedDescriptionKey: "Walkthrough export ended in state \(writer.status.rawValue)."
        ])
    }
    print("Wrote \(outputURL.path)")
}

do {
    try createVideo()
} catch {
    fputs("Walkthrough generation failed: \(error.localizedDescription)\n", stderr)
    exit(EXIT_FAILURE)
}

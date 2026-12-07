// Re-encode a work video for the web (H.264, square, fixed bitrate) and save a poster frame.
// Usage: swift encode_video.swift <input.mp4> <output.mp4> [side=900] [bitrate=3500000] [posterSeconds=0]
// Writes <output>.jpg next to the video as the poster. macOS only (AVFoundation).
// Elsewhere use: ffmpeg -i in.mp4 -vf "scale=900:900:force_original_aspect_ratio=increase,crop=900:900" -c:v libx264 -b:v 3.5M -an -movflags +faststart out.mp4
import AVFoundation
import AppKit

let a = CommandLine.arguments
guard a.count >= 3 else { print("usage: encode_video.swift <in> <out.mp4> [side] [bps] [posterSec]"); exit(1) }
let side = a.count > 3 ? Int(a[3])! : 900, bps = a.count > 4 ? Int(a[4])! : 3_500_000
let posterAt = a.count > 5 ? Double(a[5])! : 0
let asset = AVURLAsset(url: URL(fileURLWithPath: a[1]))
let track = asset.tracks(withMediaType: .video)[0]

let reader = try AVAssetReader(asset: asset)
let ro = AVAssetReaderTrackOutput(track: track, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
reader.add(ro)
let outURL = URL(fileURLWithPath: a[2]); try? FileManager.default.removeItem(at: outURL)
let writer = try AVAssetWriter(outputURL: outURL, fileType: .mp4)
writer.shouldOptimizeForNetworkUse = true
let wi = AVAssetWriterInput(mediaType: .video, outputSettings: [
  AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: side, AVVideoHeightKey: side,
  AVVideoScalingModeKey: AVVideoScalingModeResizeAspectFill,
  AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: bps, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: 60]])
wi.expectsMediaDataInRealTime = false
writer.add(wi)
reader.startReading(); writer.startWriting(); writer.startSession(atSourceTime: .zero)
while let sb = ro.copyNextSampleBuffer() { while !wi.isReadyForMoreMediaData { usleep(2000) }; wi.append(sb) }
wi.markAsFinished()
let sem = DispatchSemaphore(value: 0); writer.finishWriting { sem.signal() }; sem.wait()
guard writer.status == .completed else { print("encode failed: \(String(describing: writer.error))"); exit(2) }

// poster frame from the encoded file
let g = AVAssetImageGenerator(asset: AVURLAsset(url: outURL)); g.appliesPreferredTrackTransform = true
g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero
let cg = try g.copyCGImage(at: CMTime(seconds: posterAt, preferredTimescale: 600), actualTime: nil)
let posterURL = outURL.deletingPathExtension().appendingPathExtension("jpg")
try NSBitmapImageRep(cgImage: cg).representation(using: .jpeg, properties: [.compressionFactor: 0.75])!.write(to: posterURL)
print("saved \(outURL.path) and \(posterURL.lastPathComponent)")

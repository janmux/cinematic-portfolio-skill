// Cut a person out of a photo onto a transparent background (macOS Vision person segmentation).
// Usage: swift cutout.swift <input-image> <output.png> [size=1600]
// The output is a square PNG `size` px wide, scaled from the input's width (use a square input).
import Vision
import CoreImage
import AppKit

let a = CommandLine.arguments
guard a.count >= 3 else { print("usage: cutout.swift <in> <out.png> [size]"); exit(1) }
guard let src = CIImage(contentsOf: URL(fileURLWithPath: a[1])) else { print("cannot read \(a[1])"); exit(1) }
let size = a.count > 3 ? Int(a[3])! : 1600

let req = VNGeneratePersonSegmentationRequest()
req.qualityLevel = .accurate
req.outputPixelFormat = kCVPixelFormatType_OneComponent8
try VNImageRequestHandler(ciImage: src).perform([req])
guard let mb = req.results?.first?.pixelBuffer else { print("no person found"); exit(2) }

var mask = CIImage(cvPixelBuffer: mb)
mask = mask.transformed(by: CGAffineTransform(scaleX: src.extent.width/mask.extent.width, y: src.extent.height/mask.extent.height))
let out = src.applyingFilter("CIBlendWithMask", parameters: [kCIInputBackgroundImageKey: CIImage.empty(), kCIInputMaskImageKey: mask])
let k = CGFloat(size)/src.extent.width
let scaled = out.transformed(by: CGAffineTransform(scaleX: k, y: k))
let cg = CIContext().createCGImage(scaled, from: CGRect(x: 0, y: 0, width: size, height: Int(src.extent.height*k)))!
try NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
print("saved \(a[2])")

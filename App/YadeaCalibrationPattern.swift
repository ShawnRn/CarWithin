import CoreGraphics
import CoreVideo
import Foundation

/// Drawn in negotiated instrument pixels. The border exposes clipping and the moving marker reveals freezes.
final class YadeaCalibrationPattern {
    private var buffer: CVPixelBuffer?
    private let colorSpace = CGColorSpaceCreateDeviceRGB()

    func render(width: Int, height: Int, time: TimeInterval) -> CVPixelBuffer? {
        if buffer.map({ CVPixelBufferGetWidth($0) != width || CVPixelBufferGetHeight($0) != height }) ?? true {
            buffer = nil
            let result = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA,
                                            [kCVPixelBufferIOSurfacePropertiesKey: [:]] as CFDictionary, &buffer)
            guard result == kCVReturnSuccess else { return nil }
        }
        guard let buffer, CVPixelBufferLockBaseAddress(buffer, []) == kCVReturnSuccess else { return nil }
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: width, height: height,
                                      bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                      space: colorSpace,
                                      bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
                                        | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }

        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        context.setFillColor(gray: 0.08, alpha: 1)
        context.fill(bounds)
        context.setStrokeColor(gray: 1, alpha: 1)
        context.setLineWidth(2)
        context.stroke(bounds.insetBy(dx: 1, dy: 1))
        context.stroke(bounds.insetBy(dx: bounds.width * 0.05, dy: bounds.height * 0.05))

        let diameter = bounds.height * 0.55
        let circle = CGRect(x: bounds.midX - diameter / 2, y: bounds.midY - diameter / 2,
                            width: diameter, height: diameter)
        context.strokeEllipse(in: circle)
        context.move(to: CGPoint(x: circle.minX, y: bounds.midY))
        context.addLine(to: CGPoint(x: circle.maxX, y: bounds.midY))
        context.move(to: CGPoint(x: bounds.midX, y: circle.minY))
        context.addLine(to: CGPoint(x: bounds.midX, y: circle.maxY))
        context.strokePath()

        let progress = CGFloat(time.truncatingRemainder(dividingBy: 2) / 2)
        let markerWidth = bounds.width * 0.06
        context.setFillColor(red: 0.18, green: 0.78, blue: 1, alpha: 1)
        context.fill(CGRect(x: bounds.width * 0.08 + progress * bounds.width * 0.78,
                            y: bounds.height * 0.1, width: markerWidth, height: bounds.height * 0.045))
        return buffer
    }
}

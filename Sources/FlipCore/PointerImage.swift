import CoreImage

public enum PointerImage {
    /// Places a pointer bitmap on the captured desktop (bottom-left origin).
    /// The bitmap can be any resolution (macOS hands out up to 10x), so it is
    /// sized from the pointer's size in points, which keeps the tip on the hotspot.
    public static func placed(_ bitmap: CIImage, pointSize: CGSize, hotspot: CGPoint,
                              location: CGPoint, screenFrame: CGRect,
                              sourceSize: CGSize) -> CIImage {
        let sx = sourceSize.width / screenFrame.width
        let sy = sourceSize.height / screenFrame.height
        let scaled = bitmap.transformed(by: .init(scaleX: pointSize.width * sx / bitmap.extent.width,
                                                  y: pointSize.height * sy / bitmap.extent.height))
        let x = (location.x - screenFrame.minX - hotspot.x) * sx
        let y = (location.y - screenFrame.minY + hotspot.y - pointSize.height) * sy
        return scaled.transformed(by: .init(translationX: x, y: y))
    }

    /// A red dot centred on the exact click point, drawn over the pointer's tip.
    public static func tipDot(location: CGPoint, screenFrame: CGRect,
                              sourceSize: CGSize, radius: CGFloat = 6) -> CIImage {
        let sx = sourceSize.width / screenFrame.width
        let sy = sourceSize.height / screenFrame.height
        let center = CGPoint(x: (location.x - screenFrame.minX) * sx,
                             y: (location.y - screenFrame.minY) * sy)
        let r = radius * sx
        let gradient = CIFilter(name: "CIRadialGradient", parameters: [
            "inputCenter": CIVector(cgPoint: center),
            "inputRadius0": r,
            "inputRadius1": r + 1,
            "inputColor0": CIColor(red: 1, green: 0, blue: 0),
            "inputColor1": CIColor(red: 1, green: 0, blue: 0, alpha: 0)
        ])!.outputImage!
        return gradient.cropped(to: CGRect(x: center.x - r - 1, y: center.y - r - 1,
                                           width: 2 * r + 2, height: 2 * r + 2))
    }
}

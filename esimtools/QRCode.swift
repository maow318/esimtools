//
//  QRCode.swift
//  esimtools
//
//  eSIM LPA 二维码生成:烘焙静默区 + 高分辨率 + 最近邻缩放,保证被手机相机可靠识别。
//

import CoreImage.CIFilterBuiltins
import Foundation
#if os(macOS)
import AppKit
import UniformTypeIdentifiers
#endif

/// 生成带静默区、边缘锐利的高分辨率二维码。
/// - Parameters:
///   - string: 完整 LPA 字符串,如 `LPA:1$rsp.truphone.com$XXXX`
///   - pixelSize: 输出图像目标边长(像素)。越大越清晰,默认 660。
///   - quietZoneModules: 四周静默区宽度(以模块为单位),规范要求 ≥4,扫描更稳。
func generateQRCode(from string: String, pixelSize: Int = 660, quietZoneModules: Int = 4) -> CGImage? {
    let filter = CIFilter.qrCodeGenerator()
    filter.message = Data(string.utf8)
    // eSIM LPA 普遍使用 M 级纠错,兼顾容量与容错;更高级别会挤占容量。
    filter.correctionLevel = "M"

    guard let output = filter.outputImage else { return nil }
    let context = CIContext()
    // 基础图每个模块 = 1 像素,extent 宽度即模块数。
    guard let baseCG = context.createCGImage(output, from: output.extent) else { return nil }

    let moduleCount = Int(output.extent.width.rounded())
    guard moduleCount > 0 else { return nil }

    let totalModules = moduleCount + quietZoneModules * 2
    // 每个模块占整数像素,避免非整数缩放产生模糊/错位。
    let modulePx = max(1, pixelSize / totalModules)
    let side = modulePx * totalModules

    guard let ctx = CGContext(
        data: nil,
        width: side,
        height: side,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    // 最近邻,保证黑白模块边缘绝对锐利。
    ctx.interpolationQuality = .none

    // 纯白底(含静默区)。
    ctx.setFillColor(CGColor(gray: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: side, height: side))

    // 居中绘制二维码本体,四周自然留出静默区。
    let qrPx = modulePx * moduleCount
    let origin = quietZoneModules * modulePx
    ctx.draw(baseCG, in: CGRect(x: origin, y: origin, width: qrPx, height: qrPx))

    return ctx.makeImage()
}

#if os(macOS)
/// 将二维码 CGImage 编码为 PNG 数据。
func pngData(from cgImage: CGImage) -> Data? {
    let rep = NSBitmapImageRep(cgImage: cgImage)
    rep.size = NSSize(width: cgImage.width, height: cgImage.height)
    return rep.representation(using: .png, properties: [:])
}

/// 弹出保存面板,把二维码导出为 PNG 文件(方便打印或发给别的设备扫描)。
@MainActor
func exportQRCode(_ cgImage: CGImage, suggestedName: String = "esim-qrcode.png") {
    guard let data = pngData(from: cgImage) else { return }
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.png]
    panel.nameFieldStringValue = suggestedName
    panel.canCreateDirectories = true
    if panel.runModal() == .OK, let url = panel.url {
        try? data.write(to: url)
    }
}
#endif

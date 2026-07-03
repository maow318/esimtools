//
//  SwapService.swift
//  esimtools
//
//  说明:复制本文件为 SwapService.swift,并实现 eSIM 交换流水线的具体逻辑
//  (验证码 → 预订 → 交换 → 查询 → 下载令牌)。
//  SwapService.swift 已在 .gitignore 中忽略,不会被提交;此模板仅保留对外的类型与状态接口。
//

import Combine
import Foundation
import SwiftUI

enum SwapStep: Int, CaseIterable, Identifiable {
    case reserve, swap, fetch, download

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .reserve: return "预订 eSIM"
        case .swap: return "交换 SIM"
        case .fetch: return "查询可下载 eSIM"
        case .download: return "获取下载令牌"
        }
    }

    var icon: String {
        switch self {
        case .reserve: return "simcard"
        case .swap: return "arrow.triangle.2.circlepath"
        case .fetch: return "antenna.radiowaves.left.and.right"
        case .download: return "qrcode"
        }
    }
}

enum StepState {
    case pending, running, done, failed
}

/// eSIM 下载结果。lpaString 用于生成二维码;smDpAddress + activationCode 供手动录入兜底。
struct ESimResult: Equatable {
    let lpaString: String
    let smDpAddress: String
    let activationCode: String
}

enum MfaChannel: String, CaseIterable, Identifiable {
    case sms = "短信"
    case email = "邮箱"

    var id: String { rawValue }
}

/// eSIM 交换服务。方法体为占位实现,请在本机版本中补全与 GiffgaffClient 的交互逻辑。
@MainActor
final class SwapService: ObservableObject {
    @Published var mfaRef: String?
    @Published var mfaSignature: String?
    @Published var sentChannel: String?
    @Published var mfaChannel: MfaChannel = .sms
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var stepStates: [SwapStep: StepState] = SwapService.initialSteps
    @Published var result: ESimResult?

    private static var initialSteps: [SwapStep: StepState] {
        Dictionary(uniqueKeysWithValues: SwapStep.allCases.map { ($0, .pending) })
    }

    var codeVerified: Bool { mfaSignature != nil }

    /// Giffgaff 仅在英国时间 4:30 - 21:30 受理 eSIM 申请
    var isWithinServiceWindow: Bool {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London")!
        let components = calendar.dateComponents([.hour, .minute], from: Date())
        let minutes = (components.hour ?? 0) * 60 + (components.minute ?? 0)
        return minutes >= 4 * 60 + 30 && minutes <= 21 * 60 + 30
    }

    // MARK: - MFA

    /// 发送验证码(短信 / 邮箱通道)。
    func sendVerificationCode(token: String) async {
        errorMessage = "SwapService 尚未实现:请复制 SwapService.example.swift 为 SwapService.swift 并填入实现"
    }

    /// 校验验证码,成功后写入 mfaSignature。
    func verifyCode(_ code: String, token: String) async {
        errorMessage = "SwapService 尚未实现:请复制 SwapService.example.swift 为 SwapService.swift 并填入实现"
    }

    // MARK: - Pipeline

    /// 换设备取码:已有可下载 eSIM 时直接取下载令牌生成二维码。
    func fetchExistingESim(token: String) async {
        errorMessage = "SwapService 尚未实现:请复制 SwapService.example.swift 为 SwapService.swift 并填入实现"
    }

    /// 交换流水线:预订 → 交换 → 查询 → 下载令牌。
    func apply(memberId: String, token: String) async {
        errorMessage = "SwapService 尚未实现:请复制 SwapService.example.swift 为 SwapService.swift 并填入实现"
    }

    func reset() {
        mfaRef = nil
        mfaSignature = nil
        sentChannel = nil
        errorMessage = nil
        stepStates = Self.initialSteps
        result = nil
    }
}

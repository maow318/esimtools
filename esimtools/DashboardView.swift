//
//  DashboardView.swift
//  esimtools
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var auth: AuthService
    @StateObject private var swap = SwapService()

    var body: some View {
        HStack(alignment: .top, spacing: 24) {
            VStack(spacing: 24) {
                if let info = auth.memberInfo {
                    MemberCard(info: info)
                }
                ServiceWindowCard(isOpen: swap.isWithinServiceWindow)
                TelegramCard()
                Spacer()
                Button {
                    swap.reset()
                    auth.logout()
                } label: {
                    Label("退出登录", systemImage: "rectangle.portrait.and.arrow.right")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 4)
            }
            .frame(width: 300)

            ApplyCard(swap: swap)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(28)
        .padding(.top, 8)
    }
}

// MARK: - 会员信息

struct MemberCard: View {
    let info: MemberInfo

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [.cyan.opacity(0.5), .purple.opacity(0.5)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 72, height: 72)
                Text(String(info.memberProfile.memberName.prefix(1)).uppercased())
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .overlay(Circle().strokeBorder(.white.opacity(0.4), lineWidth: 1))

            Text(info.memberProfile.memberName)
                .font(.title3.weight(.semibold))

            Text(info.sim.phoneNumber)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)

            StatusBadge(
                text: info.sim.status.replacingOccurrences(of: "STATUS_", with: "").capitalized
            )

            Divider().overlay(.white.opacity(0.1))

            HStack {
                Text("会员 ID")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(info.memberProfile.id)
                    .font(.system(.callout, design: .monospaced))
            }
            .font(.callout)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .glassCard()
    }
}

// MARK: - 服务时间窗

struct ServiceWindowCard: View {
    let isOpen: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isOpen ? "clock.badge.checkmark" : "clock.badge.xmark")
                .font(.title2)
                .foregroundStyle(isOpen ? .green : .orange)
            VStack(alignment: .leading, spacing: 3) {
                Text(isOpen ? "服务时段内" : "当前不在服务时段")
                    .font(.callout.weight(.semibold))
                Text("英国时间 4:30 – 21:30 受理")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .glassCard(cornerRadius: 18)
    }
}

// MARK: - Telegram 群

struct TelegramCard: View {
    private let url = URL(string: "https://t.me/+BMNiJDL-Qjc5MDg1")!

    var body: some View {
        Button {
            #if os(macOS)
            NSWorkspace.shared.open(url)
            #endif
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "paperplane.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .blue], startPoint: .top, endPoint: .bottom)
                    )
                VStack(alignment: .leading, spacing: 3) {
                    Text("加入 Telegram 群")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("交流 · 求助 · 反馈")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.cyan)
            }
            .padding(16)
            .contentShape(Rectangle())
            .glassCard(cornerRadius: 18)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 申请主卡片

struct ApplyCard: View {
    @EnvironmentObject private var auth: AuthService
    @ObservedObject var swap: SwapService

    enum ApplyMode: String, CaseIterable, Identifiable {
        case convert = "转换 / 签发"
        case fetch = "换设备取码"
        var id: String { rawValue }
    }

    @State private var mode: ApplyMode = .convert
    @State private var code = ""
    @State private var countdown = 0
    @State private var showTimeAlert = false

    private var accessToken: String { auth.token?.accessToken ?? "" }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Label("eSIM 申请", systemImage: "cpu")
                    .font(.title2.weight(.bold))
                Spacer()
                if swap.isLoading {
                    ProgressView().controlSize(.small).tint(.cyan)
                }
            }

            if let result = swap.result {
                ResultView(result: result)
            } else {
                Picker("模式", selection: $mode) {
                    ForEach(ApplyMode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 260)
                .disabled(swap.isLoading)

                switch mode {
                case .convert:
                    mfaSection
                    Divider().overlay(.white.opacity(0.1))
                    pipelineSection
                case .fetch:
                    fetchSection
                }
            }

            if let error = swap.errorMessage {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.red)
            }

            Spacer(minLength: 0)
        }
        .padding(26)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .glassCard()
        .alert("不在受理时段", isPresented: $showTimeAlert) {
            Button("知道了", role: .cancel) {}
        } message: {
            Text("Giffgaff 仅在英国时间 4:30 – 21:30 受理 eSIM 申请,请稍后再试。")
        }
    }

    // MARK: 验证码

    private var mfaSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(step: "01", title: "安全验证", done: swap.codeVerified)

            if swap.codeVerified {
                Label("验证通过,已获取 MFA 签名", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(.green)
                    .font(.callout)
            } else {
                Picker("验证通道", selection: $swap.mfaChannel) {
                    ForEach(MfaChannel.allCases) { channel in
                        Text(channel.rawValue).tag(channel)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 180)
                .disabled(swap.isLoading)

                HStack(spacing: 10) {
                    TextField("6 位验证码", text: $code)
                        .textFieldStyle(.plain)
                        .font(.system(.title3, design: .monospaced))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(.cyan.opacity(0.35), lineWidth: 1)
                        )
                        .frame(width: 180)
                        .disabled(swap.mfaRef == nil || swap.isLoading)

                    Button(countdown > 0 ? "\(countdown)s" : "发送验证码") {
                        Task { await swap.sendVerificationCode(token: accessToken) }
                        startCountdown()
                    }
                    .buttonStyle(NeonButtonStyle(tint: .purple))
                    .disabled(countdown > 0 || swap.isLoading)

                    Button("校验") {
                        Task { await swap.verifyCode(code, token: accessToken) }
                    }
                    .buttonStyle(NeonButtonStyle())
                    .disabled(swap.mfaRef == nil || code.count != 6 || swap.isLoading)
                }

                if let channel = swap.sentChannel {
                    Text("验证码已发送至:\(channel)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Text("每次发送都会作废旧验证码,请务必输入最新收到的一条。")
                    .font(.caption)
                    .foregroundStyle(.orange.opacity(0.85))
            }
        }
    }

    // MARK: 流水线

    private var pipelineSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(step: "02", title: "交换流水线", done: swap.result != nil)

            ForEach(SwapStep.allCases) { step in
                StepRow(step: step, state: swap.stepStates[step] ?? .pending)
            }

            Button {
                guard swap.isWithinServiceWindow else {
                    showTimeAlert = true
                    return
                }
                guard let memberId = auth.memberInfo?.memberProfile.id else { return }
                Task { await swap.apply(memberId: memberId, token: accessToken) }
            } label: {
                Label("开始申请 eSIM", systemImage: "bolt.fill")
                    .frame(minWidth: 200)
            }
            .buttonStyle(NeonButtonStyle())
            .disabled(!swap.codeVerified || swap.isLoading)
            .padding(.top, 6)

            Text("交换成功后原 SIM 立即失效,请确认后再操作。")
                .font(.caption)
                .foregroundStyle(.orange.opacity(0.9))
        }
    }

    // MARK: 换设备取码

    private var fetchSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(step: "①", title: "获取现有 eSIM 二维码", done: false)

            Text("如果你已经签发过 eSIM(状态为「可下载」),换新设备时直接获取它的二维码扫码导入即可,无需再次验证或交换 SIM。")
                .font(.callout)
                .foregroundStyle(.secondary)

            Button {
                Task { await swap.fetchExistingESim(token: accessToken) }
            } label: {
                Label("获取二维码", systemImage: "qrcode")
                    .frame(minWidth: 200)
            }
            .buttonStyle(NeonButtonStyle())
            .disabled(swap.isLoading)
            .padding(.top, 4)

            Label("eSIM 一旦在某台设备上安装成功,通常无法再次下载。此功能适用于尚未安装、或需要重新扫码导入的情况。",
                  systemImage: "info.circle")
                .font(.caption)
                .foregroundStyle(.orange.opacity(0.9))
        }
    }

    private func sectionHeader(step: String, title: String, done: Bool) -> some View {
        HStack(spacing: 10) {
            Text(step)
                .font(.system(.caption, design: .monospaced).weight(.bold))
                .foregroundStyle(.cyan)
                .padding(6)
                .background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
            Text(title)
                .font(.headline)
            if done {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
    }

    private func startCountdown() {
        countdown = 60
        Task {
            while countdown > 0 {
                try? await Task.sleep(for: .seconds(1))
                countdown -= 1
            }
        }
    }
}

// MARK: - 步骤行

struct StepRow: View {
    let step: SwapStep
    let state: StepState

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 32, height: 32)
                switch state {
                case .running:
                    ProgressView().controlSize(.small).tint(.cyan)
                default:
                    Image(systemName: iconName)
                        .font(.system(size: 14))
                        .foregroundStyle(color)
                }
            }
            Text(step.title)
                .font(.callout)
                .foregroundStyle(state == .pending ? .secondary : .primary)
            Spacer()
            Text(stateText)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(color)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.white.opacity(state == .running ? 0.06 : 0.02), in: RoundedRectangle(cornerRadius: 12))
    }

    private var iconName: String {
        switch state {
        case .done: return "checkmark"
        case .failed: return "xmark"
        default: return step.icon
        }
    }

    private var color: Color {
        switch state {
        case .pending: return .gray
        case .running: return .cyan
        case .done: return .green
        case .failed: return .red
        }
    }

    private var stateText: String {
        switch state {
        case .pending: return "待执行"
        case .running: return "执行中"
        case .done: return "完成"
        case .failed: return "失败"
        }
    }
}

// MARK: - 结果二维码

struct ResultView: View {
    let result: ESimResult

    @State private var copiedField: String?
    @State private var qrImage: CGImage?

    var body: some View {
        VStack(spacing: 20) {
            Label("eSIM 已就绪,用手机扫码安装", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(.green)

            // 二维码:高分辨率 + 已烘焙静默区,用相机直接扫
            Group {
                if let qr = qrImage {
                    Image(decorative: qr, scale: 1)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 240, height: 240)
                        .background(.white, in: RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .cyan.opacity(0.35), radius: 20)
                } else {
                    ProgressView()
                        .frame(width: 240, height: 240)
                }
            }

            #if os(macOS)
            HStack(spacing: 12) {
                Button {
                    if let qr = qrImage { exportQRCode(qr) }
                } label: {
                    Label("保存二维码 PNG", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(NeonButtonStyle(tint: .cyan))
                .disabled(qrImage == nil)

                Button {
                    copy(result.lpaString, field: "lpa")
                } label: {
                    Label(copiedField == "lpa" ? "已复制" : "复制 LPA 串",
                          systemImage: copiedField == "lpa" ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(NeonButtonStyle(tint: copiedField == "lpa" ? .green : .purple))
            }
            #endif

            // 手动录入兜底:无法扫码时,iPhone 可手填 SM-DP+ 地址 + 激活码
            VStack(alignment: .leading, spacing: 10) {
                Text("无法扫码?手动录入")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                manualField(title: "SM-DP+ 地址", value: result.smDpAddress, field: "smdp")
                manualField(title: "激活码", value: result.activationCode, field: "code")
            }
            .padding(16)
            .frame(maxWidth: 460)
            .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))

            Text("iPhone:设置 → 蜂窝网络 → 添加 eSIM → 使用二维码 / 手动输入详情")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .task(id: result.lpaString) {
            qrImage = generateQRCode(from: result.lpaString)
        }
    }

    private func manualField(title: String, value: String, field: String) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Text(value)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.primary)
                    .textSelection(.enabled)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer()
            Button {
                copy(value, field: field)
            } label: {
                Image(systemName: copiedField == field ? "checkmark" : "doc.on.doc")
                    .foregroundStyle(copiedField == field ? .green : .cyan)
            }
            .buttonStyle(.plain)
        }
    }

    private func copy(_ string: String, field: String) {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(string, forType: .string)
        #endif
        copiedField = field
        Task {
            try? await Task.sleep(for: .seconds(2))
            if copiedField == field { copiedField = nil }
        }
    }
}

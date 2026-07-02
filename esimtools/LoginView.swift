//
//  LoginView.swift
//  esimtools
//

import SwiftUI

private struct AuthSession: Identifiable {
    let id = UUID()
    let url: URL
}

struct LoginView: View {
    @EnvironmentObject private var auth: AuthService
    @State private var authSession: AuthSession?

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            // 头部
            HStack(spacing: 16) {
                Image("AppLogo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(.white.opacity(0.18), lineWidth: 1)
                    )
                    .shadow(color: .cyan.opacity(0.28), radius: 12, y: 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Giffgaff eSIM Tools")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("将实体 SIM 一键转换为 eSIM · macOS")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }

            // 流程列表
            VStack(spacing: 10) {
                flowRow(icon: "person.badge.key", text: "登录 Giffgaff 账户(OAuth 授权)")
                flowRow(icon: "envelope.badge.shield.half.filled", text: "接收并输入安全验证码")
                flowRow(icon: "arrow.triangle.2.circlepath", text: "预订并交换 eSIM")
                flowRow(icon: "qrcode.viewfinder", text: "扫码下载 eSIM 配置")
            }

            // 登录
            VStack(alignment: .center, spacing: 12) {
                if auth.isBusy {
                    ProgressView("正在换取访问令牌…")
                        .tint(.cyan)
                        .frame(maxWidth: .infinity)
                } else {
                    Button {
                        authSession = AuthSession(url: auth.startOAuthFlow())
                    } label: {
                        Label("登录 Giffgaff", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(NeonButtonStyle())
                }

                if let error = auth.errorMessage {
                    Text(error)
                        .font(.callout)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                Text("非官方工具 · 数据仅在本机与 Giffgaff 服务器之间传输")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(34)
        .frame(width: 520)
        .glassCard(cornerRadius: 28)
        .padding(40)
        #if os(macOS)
        .sheet(item: $authSession) { session in
            AuthWebSheet(url: session.url) { code in
                authSession = nil
                Task { await auth.handleAuthorizationCode(code) }
            } onCancel: {
                authSession = nil
            }
        }
        #endif
    }

    private func flowRow(icon: String, text: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(.cyan)
                .frame(width: 24)
            Text(text)
                .font(.callout)
                .foregroundStyle(.primary.opacity(0.9))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(0.09), lineWidth: 1)
        )
    }
}

#Preview {
    ZStack {
        TechBackground()
        LoginView()
    }
    .environmentObject(AuthService())
}

//
//  GiffgaffClient.swift
//  esimtools
//
//  说明:复制本文件为 GiffgaffClient.swift,并实现与 Giffgaff 网关通信的具体逻辑
//  (OAuth 令牌交换、GraphQL 请求、MFA 挑战 / 校验)。
//  GiffgaffClient.swift 已在 .gitignore 中忽略,不会被提交;此模板仅描述对外接口。
//

import Foundation

enum GGError: LocalizedError {
    case http(Int, String)
    case graphQL(String)
    case badResponse
    case notImplemented

    var errorDescription: String? {
        switch self {
        case .http(let code, let message):
            return "HTTP \(code): \(message)"
        case .graphQL(let message):
            return message
        case .badResponse:
            return "服务器返回了无法解析的数据"
        case .notImplemented:
            return "GiffgaffClient 尚未实现:请复制 GiffgaffClient.example.swift 为 GiffgaffClient.swift 并填入实现"
        }
    }
}

/// Giffgaff 网关客户端。以下方法为对外接口占位,请在本机版本中补全具体实现。
enum GiffgaffClient {

    // MARK: - OAuth

    /// 用授权码 + PKCE verifier 换取 OAuth 令牌。
    static func exchangeToken(code: String, verifier: String) async throws -> OAuthToken {
        throw GGError.notImplemented
    }

    // MARK: - GraphQL

    /// 向 Giffgaff GraphQL 网关发起请求并解码响应。
    static func graphQL<T: Decodable>(
        _ query: String,
        variables: [String: Any] = [:],
        token: String
    ) async throws -> T {
        throw GGError.notImplemented
    }

    // MARK: - MFA (REST)

    /// 邮件验证码通道,返回挑战 ref。
    static func mfaChallengeEmail(token: String) async throws -> String {
        throw GGError.notImplemented
    }

    /// 校验验证码,返回签名 signature。
    static func validateMFA(ref: String, code: String, token: String) async throws -> String {
        throw GGError.notImplemented
    }
}

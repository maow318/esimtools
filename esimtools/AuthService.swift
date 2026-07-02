//
//  AuthService.swift
//  esimtools
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class AuthService: ObservableObject {
    @Published var token: OAuthToken?
    @Published var memberInfo: MemberInfo?
    @Published var isBusy = false
    @Published var errorMessage: String?

    private var codeVerifier = ""

    init() {
        token = Self.loadToken()
    }

    var isLoggedIn: Bool { token != nil }

    // MARK: - OAuth PKCE

    /// 构造登录入口 URL:主站登录页 → 授权页 → giffgaff:// 回调
    func startOAuthFlow() -> URL {
        codeVerifier = PKCE.generateCodeVerifier()
        let challenge = PKCE.codeChallenge(for: codeVerifier)

        var authorize = URLComponents(url: GGConstants.authorizeURL, resolvingAgainstBaseURL: false)!
        authorize.queryItems = [
            URLQueryItem(name: "client_id", value: GGConstants.clientId),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: "read"),
            URLQueryItem(name: "state", value: UUID().uuidString),
            URLQueryItem(name: "redirect_uri", value: GGConstants.redirectUri),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: challenge),
        ]

        // redirect 值里嵌套了带 & 的授权 URL,URLComponents 不会转义 &/=,必须手动全量编码
        var unreserved = CharacterSet.alphanumerics
        unreserved.insert(charactersIn: "-._~")
        let encodedRedirect = authorize.url!.absoluteString
            .addingPercentEncoding(withAllowedCharacters: unreserved)!
        return URL(string: "\(GGConstants.loginEntryURL.absoluteString)?device=app&redirect=\(encodedRedirect)")!
    }

    func handleAuthorizationCode(_ code: String) async {
        isBusy = true
        errorMessage = nil
        do {
            let token = try await GiffgaffClient.exchangeToken(code: code, verifier: codeVerifier)
            updateToken(token)
            await loadMember()
        } catch {
            errorMessage = "登录失败:\(error.localizedDescription)"
        }
        isBusy = false
    }

    // MARK: - Member

    func loadMember() async {
        guard let token else { return }
        isBusy = true
        do {
            let query = """
                query getMemberProfileAndSim {
                  memberProfile {
                    id
                    memberName
                    __typename
                  }
                  sim {
                    phoneNumber
                    status
                    __typename
                  }
                }
                """
            let info: MemberInfo = try await GiffgaffClient.graphQL(query, token: token.accessToken)
            memberInfo = info
            errorMessage = nil
        } catch {
            errorMessage = "获取会员信息失败:\(error.localizedDescription)"
            if case GGError.http(let code, _) = error, 400..<500 ~= code {
                logout()
            }
        }
        isBusy = false
    }

    func logout() {
        updateToken(nil)
        memberInfo = nil
    }

    // MARK: - Persistence

    private func updateToken(_ token: OAuthToken?) {
        self.token = token
        if let token, let data = try? JSONEncoder().encode(token) {
            UserDefaults.standard.set(data, forKey: GGConstants.tokenStorageKey)
        } else {
            UserDefaults.standard.removeObject(forKey: GGConstants.tokenStorageKey)
        }
    }

    private static func loadToken() -> OAuthToken? {
        guard let data = UserDefaults.standard.data(forKey: GGConstants.tokenStorageKey) else {
            return nil
        }
        return try? JSONDecoder().decode(OAuthToken.self, from: data)
    }
}

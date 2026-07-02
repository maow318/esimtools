//
//  GGConstants.swift
//  esimtools
//
//  说明:复制本文件为 GGConstants.swift,并填入你自己的 clientId / clientSecret。
//  GGConstants.swift 已在 .gitignore 中忽略,不会被提交。
//

import Foundation

enum GGConstants {
    static let clientId = "YOUR_CLIENT_ID"
    static let clientSecret = "YOUR_CLIENT_SECRET"
    static let redirectUri = "giffgaff://auth/callback/"

    static let authorizeURL = URL(string: "https://id.giffgaff.com/auth/oauth/authorize")!
    static let tokenURL = URL(string: "https://id.giffgaff.com/auth/oauth/token")!
    static let loginEntryURL = URL(string: "https://www.giffgaff.com/auth/login")!
    static let mfaChallengeURL = URL(string: "https://id.giffgaff.com/v4/mfa/challenge/me")!
    static let mfaValidationURL = URL(string: "https://id.giffgaff.com/v4/mfa/validation")!
    static let graphQLURL = URL(string: "https://publicapi.giffgaff.com/gateway/graphql")!

    static let tokenStorageKey = "gg.oauth.token"

    // Giffgaff 网关校验 App 标识头
    static let appHeaders: [String: String] = [
        "x-gg-app-os": "iOS",
        "x-gg-app-os-version": "26.1",
        "x-gg-app-build-number": "722",
        "x-gg-app-device-manufacturer": "Apple",
        "x-gg-app-version": "17.54.1",
        "x-gg-app-device-model": "iPhone",
        "x-gg-app-device-id": "iPhone17,1",
    ]
}

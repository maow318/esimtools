//
//  Models.swift
//  esimtools
//

import Foundation

struct OAuthToken: Codable, Equatable {
    let tokenType: String
    let accessToken: String
    let refreshToken: String?
    let expiresIn: Int?

    enum CodingKeys: String, CodingKey {
        case tokenType = "token_type"
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
    }
}

// MARK: - GraphQL

struct GraphQLResponse<T: Decodable>: Decodable {
    struct GQLError: Decodable {
        let message: String
    }

    let data: T?
    let errors: [GQLError]?
}

struct MemberInfo: Codable {
    let memberProfile: MemberProfile
    let sim: SimInfo
}

struct MemberProfile: Codable {
    let id: String
    let memberName: String
}

struct SimInfo: Codable {
    let phoneNumber: String
    let status: String
}

struct MfaChallengeData: Decodable {
    struct Challenge: Decodable {
        struct Method: Decodable {
            let value: String
            let channel: String
        }

        let ref: String
        let methods: [Method]?
    }

    let simSwapMfaChallenge: Challenge
}

struct ESim: Codable {
    let ssn: String
    let activationCode: String
}

struct ReserveESimData: Decodable {
    struct Reservation: Decodable {
        let id: String
        let status: String
        let esim: ESim
    }

    let reserveESim: Reservation
}

struct SwapSimData: Decodable {
    struct Swap: Decodable {
        let old: ESim?
        let new: ESim
    }

    let swapSim: Swap
}

struct GetESimsData: Decodable {
    struct Item: Decodable {
        let ssn: String
    }

    let eSims: [Item]
}

struct ESimDownloadTokenData: Decodable {
    struct DownloadToken: Decodable {
        let id: String
        let host: String
        let matchingId: String
        let lpaString: String
    }

    let eSimDownloadToken: DownloadToken
}

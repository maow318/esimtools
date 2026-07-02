//
//  ContentView.swift
//  esimtools
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var auth: AuthService

    var body: some View {
        ZStack {
            TechBackground()

            if auth.memberInfo != nil {
                DashboardView()
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                LoginView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: auth.memberInfo?.memberProfile.id)
        .frame(minWidth: 980, minHeight: 640)
        .task {
            if auth.isLoggedIn && auth.memberInfo == nil {
                await auth.loadMember()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService())
}

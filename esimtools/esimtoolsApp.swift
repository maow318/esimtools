//
//  esimtoolsApp.swift
//  esimtools
//
//  Created for esimtools.
//

import SwiftUI

@main
struct esimtoolsApp: App {
    @StateObject private var auth = AuthService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(auth)
                .preferredColorScheme(.dark)
                #if os(macOS)
                .containerBackground(.ultraThinMaterial, for: .window)
                #endif
        }
        #if os(macOS)
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1020, height: 680)
        #endif
    }
}

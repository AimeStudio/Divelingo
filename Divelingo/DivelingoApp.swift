//
//  DivelingoApp.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import SwiftUI

@main
struct DivelingoApp: App {
    @StateObject private var viewModel = SignalLibraryViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}

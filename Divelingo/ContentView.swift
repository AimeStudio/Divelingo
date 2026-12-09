//
//  ContentView.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            LibraryView()
                .tabItem {
                    Label("Library", systemImage: "books.vertical")
                }

            PracticeView()
                .tabItem {
                    Label("Practice", systemImage: "hand.raised")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SignalLibraryViewModel())
}

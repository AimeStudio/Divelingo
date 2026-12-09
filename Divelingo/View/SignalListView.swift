//
//  SignalListView.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import SwiftUI

struct SignalListView: View {
    @EnvironmentObject var viewModel: SignalLibraryViewModel
    let category: SignalCategory

    var body: some View {
        List(viewModel.signals(in: category)) { signal in
            NavigationLink(value: signal) {
                HStack(spacing: 12) {
                    SignalImage(signal: signal)
                        .frame(width: 72, height: 72)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(signal.name)
                            .font(.headline)
                        Text(signal.howTo)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .listSectionSeparator(.hidden)
        }
        .listStyle(.plain)
        .navigationTitle(category.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}

#Preview {
    NavigationStack {
        SignalListView(category: .status)
    }
    .environmentObject(SignalLibraryViewModel())
}

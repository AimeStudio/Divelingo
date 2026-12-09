//
//  LibraryView.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var viewModel: SignalLibraryViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(viewModel.categories) { category in
                        NavigationLink(value: category) {
                            CategoryCard(category: category,
                                         signalCount: viewModel.signals(in: category).count,
                                         previews: viewModel.previewSignals(in: category))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("Library")
            .navigationDestination(for: SignalCategory.self) { category in
                SignalListView(category: category)
            }
            .navigationDestination(for: Signal.self) { signal in
                SignalDetailView(signal: signal)
            }
        }
    }
}

struct CategoryCard: View {
    let category: SignalCategory
    let signalCount: Int
    let previews: [Signal]

    private let tileSlots = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.title)
                        .font(.headline)
                    Text("\(signalCount) signals")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                ForEach(0..<tileSlots, id: \.self) { index in
                    if index < previews.count {
                        SignalImage(signal: previews[index])
                            .aspectRatio(4 / 3, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                    } else {
                        Color.clear
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .accessibilityHidden(true)
        }
        .padding()
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.accentColor, lineWidth: 1.5)
        )
        .contentShape(Rectangle())
    }
}

#Preview {
    LibraryView()
        .environmentObject(SignalLibraryViewModel())
}

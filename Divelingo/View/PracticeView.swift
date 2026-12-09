//
//  PracticeView.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/3/26.
//

import SwiftUI

struct PracticeView: View {
    @EnvironmentObject var viewModel: SignalLibraryViewModel

    var body: some View {
        NavigationStack {
            List {
                quickDrillCard
                    .listRowSeparator(.hidden)

                Section {
                    if viewModel.masteredSignals.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "hand.raised")
                                .font(.system(size: 48))
                            Text("No signals mastered yet")
                                .font(.title3.bold())
                        }
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .listRowSeparator(.hidden)
                    } else {
                        ForEach(viewModel.masteredSignals) { signal in
                            masteredRow(for: signal)
                        }
                    }
                } header: {
                    masteredHeader
                }
                .listSectionSeparator(.hidden)
            }
            .listStyle(.plain)
            .navigationTitle("Practice")
        }
    }

    private var quickDrillCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Image(systemName: "bolt.fill")
                    .font(.title)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Coming soon")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray5), in: Capsule())
                    .foregroundStyle(.secondary)
            }
            Text("Quick drill")
                .font(.title2.bold())
                .foregroundStyle(.secondary)
            Text("Test yourself on 5 random signals.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.secondary, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        )
        .accessibilityElement(children: .combine)
    }

    private var masteredHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mastered signals")
                .font(.title2.bold())
                .foregroundStyle(Color.primary)

            HStack(spacing: 12) {
                ProgressView(value: viewModel.masteryProgress)
                Text("\(viewModel.masteredCount) of \(viewModel.totalSignalCount)")
                    .font(.subheadline)
                    .foregroundStyle(Color.primary)
                    .monospacedDigit()
            }
        }
        .textCase(nil)
        .padding(.vertical, 4)
    }

    private func masteredRow(for signal: Signal) -> some View {
        HStack(spacing: 12) {
            SignalImage(signal: signal)
                .frame(width: 72, height: 72)
            VStack(alignment: .leading, spacing: 2) {
                Text(signal.name)
                    .font(.headline)
                Text(signal.category.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.accentColor)
        }
    }
}

#Preview {
    PracticeView()
        .environmentObject(SignalLibraryViewModel())
}

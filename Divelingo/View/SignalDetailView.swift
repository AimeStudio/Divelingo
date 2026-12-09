//
//  SignalDetailView.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import SwiftUI

struct SignalDetailView: View {
    @EnvironmentObject var viewModel: SignalLibraryViewModel

    @State private var signal: Signal

    @State private var isPracticing = false

    init(signal: Signal) {
        _signal = State(initialValue: signal)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SignalImage(signal: signal, cornerRadius: 16)
                        .aspectRatio(1, contentMode: .fit)

                    Text(signal.name)
                        .font(.title.bold())

                    infoSection(title: "How to make it", text: signal.howTo)
                    infoSection(title: "When you'd use it", text: signal.whenToUse)

                    practiceSection
                }
                .padding()
            }

            Divider()

            pager
        }
        .navigationTitle(signal.category.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        .fullScreenCover(isPresented: $isPracticing) {
            CameraPracticeView(signal: signal) {
                viewModel.markMastered(signal)
            }
        }
    }

    private func infoSection(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(text)
        }
    }

    private var practiceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                isPracticing = true
            } label: {
                Text("Practice signal")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(signal.cameraReady ? Color.accentColor : Color(.systemGray5),
                                in: RoundedRectangle(cornerRadius: 12))
                    .foregroundStyle(signal.cameraReady ? Color(.systemBackground) : Color.secondary)
            }
            .disabled(!signal.cameraReady)

            if !signal.cameraReady {
                Label("Camera practice isn't available for this signal yet.",
                      systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var pager: some View {
        let position = viewModel.position(of: signal)
        let previous = viewModel.previous(before: signal)
        let next = viewModel.next(after: signal)

        return HStack {
            Button {
                if let previous { signal = previous }
            } label: {
                Label("Previous", systemImage: "chevron.left")
            }
            .disabled(previous == nil)

            Spacer()

            Text("\(position.index) / \(position.total)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()

            Spacer()

            Button {
                if let next { signal = next }
            } label: {
                HStack(spacing: 4) {
                    Text("Next")
                    Image(systemName: "chevron.right")
                }
            }
            .disabled(next == nil)
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        SignalDetailView(signal: SignalLibrary().signal(withID: "low-on-air")!)
    }
    .environmentObject(SignalLibraryViewModel())
}

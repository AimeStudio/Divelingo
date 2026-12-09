//
//  CameraPracticeView.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/5/26.
//

import SwiftUI

struct CameraPracticeView: View {
    @StateObject private var viewModel: CameraPracticeViewModel
    @Environment(\.dismiss) private var dismiss

    init(signal: Signal, onPass: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: CameraPracticeViewModel(signal: signal, onPass: onPass))
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch viewModel.cameraState {
            case .starting, .running:
                CameraPreview(session: viewModel.session,
                              fingerChains: viewModel.fingerChains)
                    .ignoresSafeArea()
            case .denied:
                message(title: "Camera access is off",
                        detail: "Turn it on in Settings > Privacy & Security > Camera > Divelingo.")
            case .unavailable:
                message(title: "Camera unavailable",
                        detail: "Camera practice needs an iPhone with a front camera.")
            }
        }
        .overlay(alignment: .topTrailing) {
            closeButton
        }
        .overlay(alignment: .bottom) {
            statusCard
        }
        .task {
            await viewModel.start()
        }
        .onDisappear {
            viewModel.stop()
        }
        .sensoryFeedback(.success, trigger: viewModel.status == .passed)
        .animation(.default, value: viewModel.status)
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.headline)
                .foregroundStyle(.white)
                .padding(12)
                .background(.black.opacity(0.4), in: Circle())
        }
        .accessibilityLabel("Close")
        .padding()
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                SignalImage(signal: viewModel.signal)
                    .frame(width: 64, height: 64)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Try this signal")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.signal.name)
                        .font(.headline)
                }
            }

            Divider()

            switch viewModel.status {
            case .searching:
                Label("Show your hand to the camera.", systemImage: "hand.raised")
                    .foregroundStyle(.secondary)

            case .holding:
                Text("Hand found. Hold the signal.")

            case .passed:
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Color.accentColor)
                    Text("Congrats! You've mastered the signal.")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 12))
                            .foregroundStyle(Color(.systemBackground))
                    }
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding()
    }

    private func message(title: String, detail: String) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.headline)
            Text(detail)
                .font(.subheadline)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white)
        .padding(32)
    }
}

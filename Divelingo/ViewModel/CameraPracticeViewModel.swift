//
//  CameraPracticeViewModel.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/5/26.
//

import Foundation
import Combine
import AVFoundation

final class CameraPracticeViewModel: ObservableObject {
    enum CameraState {
        case starting
        case running
        case denied
        case unavailable
    }

    let signal: Signal
    private let camera = HandPoseCamera()

    var session: AVCaptureSession {
        camera.session
    }

    @Published private(set) var cameraState: CameraState = .starting
    @Published private(set) var fingerChains: [[CGPoint]] = []
    @Published private(set) var status: PracticeStatus = .searching

    private var detector: PassDetector
    private let onPass: () -> Void

    init(signal: Signal, onPass: @escaping () -> Void) {
        self.signal = signal
        self.onPass = onPass
        detector = PassDetector(targetLabel: signal.id, requiredFrames: 15)
    }

    func start() async {
        guard cameraState == .starting else { return }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            break
        case .notDetermined:
            guard await AVCaptureDevice.requestAccess(for: .video) else {
                cameraState = .denied
                return
            }
        default:
            cameraState = .denied
            return
        }

        do {
            try camera.configure()
        } catch {
            cameraState = .unavailable
            return
        }

        camera.onFrame = { [weak self] frame in
            Task { @MainActor in
                self?.handle(frame)
            }
        }
        camera.start()
        cameraState = .running
    }

    func stop() {
        camera.stop()
    }

    private func handle(_ frame: HandFrame) {
        fingerChains = frame.fingerChains
        guard status != .passed else { return }

        if let prediction = frame.prediction {
            if detector.record(label: prediction.label, confidence: prediction.confidence) {
                onPass()
            }
        } else {
            detector.recordNoHand()
        }
        status = detector.status
    }
}

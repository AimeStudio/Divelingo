//
//  HandPoseCamera.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/5/26.
//

import AVFoundation
import Vision

nonisolated struct HandFrame: Sendable {
    let fingerChains: [[CGPoint]]
    let prediction: SignalPrediction?

    static let noHand = HandFrame(fingerChains: [], prediction: nil)
}

nonisolated enum CameraError: Error {
    case noFrontCamera
    case setupFailed
}

nonisolated final class HandPoseCamera: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    let session = AVCaptureSession()

    var onFrame: (@Sendable (HandFrame) -> Void)?

    private let sessionQueue = DispatchQueue(label: "Divelingo.camera.session")
    private let videoQueue = DispatchQueue(label: "Divelingo.camera.frames")
    private var isConfigured = false

    private let classifier: OKSignalClassifier?

    private let handPoseRequest: VNDetectHumanHandPoseRequest = {
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 1
        return request
    }()

    private static let minimumJointConfidence: Float = 0.3

    override init() {
        do {
            classifier = try OKSignalClassifier()
        } catch {
            classifier = nil
            print("HandPoseCamera: could not load OKClassifier: \(error)")
        }
        super.init()
    }

    func configure() throws {
        guard !isConfigured else { return }

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            throw CameraError.noFrontCamera
        }
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else { throw CameraError.setupFailed }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: videoQueue)
        guard session.canAddOutput(output) else { throw CameraError.setupFailed }
        session.addOutput(output)

        isConfigured = true
    }

    func start() {
        sessionQueue.async { [session] in
            if !session.isRunning { session.startRunning() }
        }
    }

    func stop() {
        sessionQueue.async { [session] in
            if session.isRunning { session.stopRunning() }
        }
    }

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        let handler = VNImageRequestHandler(cmSampleBuffer: sampleBuffer, orientation: .leftMirrored, options: [:])
        do {
            try handler.perform([handPoseRequest])
            guard let observation = handPoseRequest.results?.first else {
                onFrame?(.noHand)
                return
            }
            let frame = try makeFrame(from: observation)
            onFrame?(frame)
        } catch {
            onFrame?(.noHand)
        }
    }

    private func makeFrame(from observation: VNHumanHandPoseObservation) throws -> HandFrame {
        let points = try observation.recognizedPoints(.all)

        func point(_ joint: VNHumanHandPoseObservation.JointName) -> CGPoint? {
            guard let found = points[joint], found.confidence > Self.minimumJointConfidence else { return nil }
            return CGPoint(x: 1 - found.location.y, y: found.location.x)
        }

        let fingers: [[VNHumanHandPoseObservation.JointName]] = [
            [.wrist, .thumbCMC, .thumbMP, .thumbIP, .thumbTip],
            [.wrist, .indexMCP, .indexPIP, .indexDIP, .indexTip],
            [.wrist, .middleMCP, .middlePIP, .middleDIP, .middleTip],
            [.wrist, .ringMCP, .ringPIP, .ringDIP, .ringTip],
            [.wrist, .littleMCP, .littlePIP, .littleDIP, .littleTip]
        ]
        let chains = fingers.map { finger in finger.compactMap { point($0) } }

        let poses = try observation.keypointsMultiArray()
        let prediction = classifier?.predict(poses: poses)

        return HandFrame(fingerChains: chains, prediction: prediction)
    }
}

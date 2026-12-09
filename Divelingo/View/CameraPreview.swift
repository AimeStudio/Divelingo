//
//  CameraPreview.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/5/26.
//

import SwiftUI
import UIKit
import AVFoundation

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    let fingerChains: [[CGPoint]]

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ view: PreviewView, context: Context) {
        view.drawHand(fingerChains)
    }

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

        var previewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }

        private let lineLayer = CAShapeLayer()
        private let dotLayer = CAShapeLayer()

        override init(frame: CGRect) {
            super.init(frame: frame)
            let teal = UIColor(named: "AccentColor") ?? .systemTeal

            lineLayer.strokeColor = teal.cgColor
            lineLayer.fillColor = nil
            lineLayer.lineWidth = 3
            lineLayer.lineCap = .round
            lineLayer.lineJoin = .round

            dotLayer.fillColor = UIColor.white.cgColor
            dotLayer.strokeColor = teal.cgColor
            dotLayer.lineWidth = 2

            layer.addSublayer(lineLayer)
            layer.addSublayer(dotLayer)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) is not used")
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            lineLayer.frame = bounds
            dotLayer.frame = bounds
        }

        func drawHand(_ chains: [[CGPoint]]) {
            let lines = UIBezierPath()
            let dots = UIBezierPath()

            for chain in chains {
                let points = chain.map { previewLayer.layerPointConverted(fromCaptureDevicePoint: $0) }
                guard let first = points.first else { continue }

                lines.move(to: first)
                for point in points.dropFirst() {
                    lines.addLine(to: point)
                }
                for point in points {
                    dots.append(UIBezierPath(arcCenter: point, radius: 5,
                                             startAngle: 0, endAngle: .pi * 2, clockwise: true))
                }
            }

            CATransaction.begin()
            CATransaction.setDisableActions(true)
            lineLayer.path = lines.cgPath
            dotLayer.path = dots.cgPath
            CATransaction.commit()
        }
    }
}

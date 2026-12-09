//
//  PassDetector.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import Foundation

enum PracticeStatus: Equatable {
    case searching
    case holding
    case passed
}

struct PassDetector {
    let targetLabel: String
    let confidenceThreshold: Double
    let requiredFrames: Int

    private(set) var streak = 0
    private(set) var handVisible = false

    var status: PracticeStatus {
        if hasPassed { return .passed }
        return handVisible ? .holding : .searching
    }

    init(targetLabel: String, confidenceThreshold: Double = 0.8, requiredFrames: Int = 5) {
        self.targetLabel = targetLabel
        self.confidenceThreshold = confidenceThreshold
        self.requiredFrames = requiredFrames
    }

    var hasPassed: Bool { streak >= requiredFrames }

    mutating func record(label: String, confidence: Double) -> Bool {
        guard !hasPassed else { return false }
        handVisible = true

        if label == targetLabel && confidence >= confidenceThreshold {
            streak += 1
        } else {
            streak = 0
        }
        return hasPassed
    }

    mutating func recordNoHand() {
        guard !hasPassed else { return }
        handVisible = false
        streak = 0
    }
}

//
//  OKSignalClassifier.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/7/26.
//

import CoreML

nonisolated struct SignalPrediction: Sendable {
    let label: String
    let confidence: Double
}

nonisolated enum ClassifierError: Error {
    case modelMissing
}

nonisolated final class OKSignalClassifier: @unchecked Sendable {
    private let model: MLModel

    init() throws {
        guard let url = Bundle.main.url(forResource: "OKClassifier", withExtension: "mlmodelc") else {
            throw ClassifierError.modelMissing
        }
        model = try MLModel(contentsOf: url)
    }

    func predict(poses: MLMultiArray) -> SignalPrediction? {
        guard let input = try? MLDictionaryFeatureProvider(dictionary: ["poses": MLFeatureValue(multiArray: poses)]),
              let output = try? model.prediction(from: input),
              let label = output.featureValue(for: "label")?.stringValue,
              let probabilities = output.featureValue(for: "labelProbabilities")?.dictionaryValue
        else { return nil }

        let confidence = probabilities[AnyHashable(label)]?.doubleValue ?? 0
        return SignalPrediction(label: label, confidence: confidence)
    }
}

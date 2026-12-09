//
//  SignalLibrary.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import Foundation

struct SignalLibrary {
    let signals: [Signal]

    init(bundle: Bundle = .main, fileName: String = "signals") {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            fatalError("\(fileName).json is missing from the app bundle.")
        }
        do {
            let data = try Data(contentsOf: url)
            signals = try JSONDecoder().decode([Signal].self, from: data)
        } catch {
            fatalError("Could not decode \(fileName).json: \(error)")
        }
    }

    func signals(in category: SignalCategory) -> [Signal] {
        signals.filter { $0.category == category }
    }

    func signal(withID id: String) -> Signal? {
        signals.first { $0.id == id }
    }

    func position(of signal: Signal) -> (index: Int, total: Int) {
        let list = signals(in: signal.category)
        let index = (list.firstIndex(of: signal) ?? 0) + 1
        return (index, list.count)
    }

    func next(after signal: Signal) -> Signal? {
        neighbor(of: signal, offset: 1)
    }

    func previous(before signal: Signal) -> Signal? {
        neighbor(of: signal, offset: -1)
    }

    private func neighbor(of signal: Signal, offset: Int) -> Signal? {
        let list = signals(in: signal.category)
        guard let index = list.firstIndex(of: signal) else { return nil }
        let target = index + offset
        return list.indices.contains(target) ? list[target] : nil
    }
}

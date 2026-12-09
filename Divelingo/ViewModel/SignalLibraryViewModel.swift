//
//  SignalLibraryViewModel.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import Foundation
import Combine

final class SignalLibraryViewModel: ObservableObject {
    @Published private(set) var masteredIDs: Set<String>

    private let library: SignalLibrary
    private let store: MasteryStore

    init(library: SignalLibrary = SignalLibrary(), store: MasteryStore = MasteryStore()) {
        self.library = library
        self.store = store
        masteredIDs = store.load()
    }

    var categories: [SignalCategory] {
        SignalCategory.allCases
    }

    func signals(in category: SignalCategory) -> [Signal] {
        library.signals(in: category)
    }

    func previewSignals(in category: SignalCategory, count: Int = 3) -> [Signal] {
        Array(library.signals(in: category).prefix(count))
    }

    func previous(before signal: Signal) -> Signal? {
        library.previous(before: signal)
    }

    func next(after signal: Signal) -> Signal? {
        library.next(after: signal)
    }

    func position(of signal: Signal) -> (index: Int, total: Int) {
        library.position(of: signal)
    }

    var masteredSignals: [Signal] {
        library.signals.filter { masteredIDs.contains($0.id) }
    }

    var masteredCount: Int {
        masteredSignals.count
    }

    var totalSignalCount: Int {
        library.signals.count
    }

    var masteryProgress: Double {
        guard totalSignalCount > 0 else { return 0 }
        return Double(masteredCount) / Double(totalSignalCount)
    }

    func isMastered(_ signal: Signal) -> Bool {
        masteredIDs.contains(signal.id)
    }

    func markMastered(_ signal: Signal) {
        guard !isMastered(signal) else { return }
        masteredIDs.insert(signal.id)
        store.save(masteredIDs)
    }
}

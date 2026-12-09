//
//  MasteryStore.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import Foundation

struct MasteryStore {
    private let fileURL: URL

    init(fileName: String = "mastered.json") {
        fileURL = URL.documentsDirectory.appending(path: fileName)
    }

    func load() -> Set<String> {
        guard let data = try? Data(contentsOf: fileURL),
              let ids = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return Set(ids)
    }

    func save(_ ids: Set<String>) {
        do {
            let data = try JSONEncoder().encode(ids.sorted())
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("MasteryStore: could not save progress: \(error)")
        }
    }
}

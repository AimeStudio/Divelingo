//
//  Signal.swift
//  Divelingo
//
//  Created by Aimee Jin on 12/2/26.
//

import Foundation

enum SignalCategory: String, Codable, CaseIterable, Identifiable {
    case status
    case movement
    case air
    case marineLife

    var id: String { rawValue }

    var title: String {
        switch self {
        case .status:     return "Status & well-being"
        case .movement:   return "Movement & direction"
        case .air:        return "Air & emergencies"
        case .marineLife: return "Marine life"
        }
    }
}

struct Signal: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let imageName: String
    let category: SignalCategory
    let howTo: String
    let whenToUse: String
    let cameraReady: Bool
}

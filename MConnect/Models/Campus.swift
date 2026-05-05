//
//  Campus.swift
//  MConnect
//

import Foundation

enum Campus: String, Codable, CaseIterable, Identifiable {
    case lehi = "Lehi"
    case orem = "Orem"
    case provo = "Provo"
    case spanishFork = "Spanish Fork"

    var id: String { rawValue }
}

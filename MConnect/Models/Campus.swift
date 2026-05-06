//
//  Campus.swift
//  MConnect
//

import Foundation

enum Campus: String, Codable, CaseIterable, Identifiable {
    case lehi = "Lehi"
    case orem = "Orem"
    case payson = "Payson"
    case provo = "Provo"
    case spanishFork = "Spanish Fork"
    case wasatch = "Wasatch"

    var id: String { rawValue }
}

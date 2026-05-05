//
//  Program.swift
//  MConnect
//

import Foundation

enum Program: String, Codable, CaseIterable, Identifiable {
    case digitalDesign = "Digital Design"
    case iosDevelopment = "iOS Development"
    case welding = "Welding"
    case nursing = "Nursing"

    var id: String { rawValue }
}

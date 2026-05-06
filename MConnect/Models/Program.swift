//
//  Program.swift
//  MConnect
//

import Foundation

enum Program: String, Codable, CaseIterable, Identifiable {
    case advancedEmergencyMedicalTechnician = "Advanced Emergency Medical Technician"
    case artisanBaking = "Artisan Baking"
    case automationTechnology = "Automation Technology"
    case automotiveMaintenanceAndLightRepair = "Automotive Maintenance and Light Repair"
    case automotiveTechnology = "Automotive Technology"
    case basicLifeSupport = "Basic Life Support"
    case civilConstructionI = "Civil Construction I"
    case commercialDriversLicenseClassA = "Commercial Driver’s License Class A"
    case cosmetology = "Cosmetology"
    case culinaryArts = "Culinary Arts"
    case dataTechnology = "Data Technology"
    case dentalAssisting = "Dental Assisting"
    case dieselTechnology = "Diesel Technology"
    case digitalDesign = "Digital Design"
    case digitalMarketingAndAnalytics = "Digital Marketing and Analytics"
    case electricalApprenticeship = "Electrical Apprenticeship"
    case emergencyMedicalTechnician = "Emergency Medical Technician"
    case fabricationAndFitting = "Fabrication and Fitting"
    case hvacrTechnician = "HVACR Technician"
    case iosAppDevelopment = "iOS App Development"
    case ivFoundations = "IV Foundations"
    case limitedXRayTechnician = "Limited X-Ray Technician"
    case machiningTechnology = "Machining Technology"
    case masterHairDesignAndMasterBarber = "Master Hair Design and Master Barber"
    case medicalAssistant = "Medical Assistant"
    case medicalAssistantSelfPaced = "Medical Assistant Self-Paced"
    case medicalCodingAndBilling = "Medical Coding and Billing"
    case nailTechnician = "Nail Technician"
    case networkingAndCybersecurity = "Networking and Cybersecurity"
    case nursingAssistant = "Nursing Assistant"
    case pharmacyTechnician = "Pharmacy Technician"
    case phlebotomy = "Phlebotomy"
    case pipeWelding = "Pipe Welding"
    case plumbingApprenticeship = "Plumbing Apprenticeship"
    case practicalNursing = "Practical Nursing"
    case radiographyTechnology = "Radiography Technology"
    case softwareQualityAssurance = "Software Quality Assurance"
    case sterileProcessingTechnician = "Sterile Processing Technician"
    case summerStem = "Summer Stem"
    case surgicalTechnology = "Surgical Technology"
    case vehicleEmissionsTestPrep = "Vehicle Emissions Test Prep"
    case vehicleSafetyInspection = "Vehicle Safety Inspection"
    case webProgrammingAndDevelopment = "Web Programming and Development"
    case weldingTechnology = "Welding Technology"

    var id: String { rawValue }
}

//
//  Converters.swift
//  2ndOpinion
//
//  Created by work on 12.09.2024.
//

import Foundation

class UnitConverter {
    
    // MARK: - Weight Conversion Methods
    
    func kilogramsToPounds(_ kg: Double) -> Double {
        return kg * 2.20462
    }
    
    func poundsToKilograms(_ lbs: Double) -> Double {
        return lbs / 2.20462
    }
    
    func kilogramsToPoundsString(_ kg: Double) -> String {
        let pounds = kilogramsToPounds(kg)
        return String(format: "%.2f lb", pounds)
    }
    
    func poundsToKilogramsString(_ lbs: Double) -> String {
        let kilograms = poundsToKilograms(lbs)
        return String(format: "%.2f kg", kilograms)
    }
    
    func getWeightByLocale(_ value: Double) -> String {
        if Locale.current.measurementSystem == .metric {
            return "\(value) kg"
        } else {
            return kilogramsToPoundsString(value)
        }
    }
    
    // MARK: - Height Conversion Methods
    
    func centimetersToFeetAndInches(_ cm: Double) -> String {
        let totalInches = cm / 2.54
        let feet = Int(totalInches / 12)
        let inches = Int(totalInches.truncatingRemainder(dividingBy: 12))
        return "\(feet)'\(inches)\""
    }
    
    func feetAndInchesToCentimeters(feet: Int, inches: Int) -> Double {
        let totalInches = (feet * 12) + inches
        return Double(totalInches) * 2.54
    }
    
    func getHeightByLocale(_ cm: Double) -> String {
        if Locale.current.measurementSystem == .metric {
            return String(format: "%.2f cm", cm)
        } else {
            return centimetersToFeetAndInches(cm)
        }
    }
    
    func generateHeightOptions() -> [String] {
        var options: [String] = []
        let isMetric = Locale.current.measurementSystem == .metric
        
        if isMetric {
            for cm in stride(from: 90.0, through: 240.0, by: 1.0) {
                options.append(String(format: "%.0f %@", cm, "cm".localized))
            }
        } else {
            for feet in 3...7 {
                for inches in 0...11 {
                    let totalHeightInCm = Double(feet) * 30.48 + Double(inches) * 2.54
                    if totalHeightInCm >= 90.0 && totalHeightInCm <= 240.0 {
                        options.append("\(feet)'\(inches)\"")
                    }
                }
            }
        }
        return options
    }
    
    func generateWeightOptions() -> [String] {
        var options: [String] = []
        let isMetric = Locale.current.measurementSystem == .metric
        
        if isMetric {
            for kg in stride(from: 30.0, through: 350.0, by: 0.5) {
                options.append(String(format: "%.1f %@", kg, "kg".localized))
            }
        } else {
            for lbs in stride(from: 70.0, through: 772.0, by: 1.0) {
                options.append(String(format: "%.0f %@", lbs, "lb".localized))
            }
        }
        return options
    }
}

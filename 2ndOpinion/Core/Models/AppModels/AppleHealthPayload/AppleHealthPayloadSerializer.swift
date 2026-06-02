//
//  AppleHealthPayloadSerializer.swift
//  2ndOpinion
//
//  Created by Codex on 27.03.2026.
//

import Foundation

enum AppleHealthPayloadSerializer {
    private enum AggregationRule {
        case sum
        case average
        case latest
    }

    private static let aggregationRules: [String: AggregationRule] = [
        "activeEnergy": .average,
        "basalEnergy": .average,
        "flightsClimbed": .average,
        "walkingSpeed": .average,
        "walkingStepLength": .average,
        "walkingAsymmetryPercentage": .average,
        "walkingDoubleSupportPercentage": .average,

        "inhalerUsage": .sum,
        "insulinDelivery": .sum,
        "numberOfAlcoholicBeverages": .sum,
        "mindfulSession": .sum,
        "appleStandHour": .sum,
        "numberOfTimesFallen": .sum,
        "timeInDaylight": .sum,
        "dietaryWater": .sum,
        "dietaryEnergyConsumed": .sum,
        "fiber": .sum,
        "sodium": .sum,
        "cholesterol": .sum,
        "dietaryProtein": .sum,
        "dietaryCarbohydrates": .sum,
        "dietarySugar": .sum,
        "dietaryFatTotal": .sum,
        "dietaryFatSaturated": .sum,
        "dietaryFatMonounsaturated": .sum,
        "dietaryFatPolyunsaturated": .sum,
        "dietaryCaffeine": .sum,
        "dietaryVitaminA": .sum,
        "dietaryVitaminB6": .sum,
        "dietaryVitaminB12": .sum,
        "dietaryVitaminC": .sum,
        "dietaryVitaminD": .sum,
        "dietaryVitaminE": .sum,
        "dietaryVitaminK": .sum,
        "dietaryThiamin": .sum,
        "dietaryRiboflavin": .sum,
        "dietaryNiacin": .sum,
        "dietaryFolate": .sum,
        "dietaryBiotin": .sum,
        "dietaryPantothenicAcid": .sum,
        "dietaryCalcium": .sum,
        "dietaryIron": .sum,
        "dietaryPotassium": .sum,
        "dietaryMagnesium": .sum,
        "dietaryZinc": .sum,
        "dietaryPhosphorus": .sum,
        "dietaryIodine": .sum,
        "dietarySelenium": .sum,
        "dietaryCopper": .sum,
        "dietaryManganese": .sum,
        "dietaryChromium": .sum,
        "dietaryMolybdenum": .sum,
        "dietaryChloride": .sum,

        "environmentalAudioExposure": .average,
        "headphoneAudioExposure": .average,
        "environmentalSoundReduction": .average,
        "uvExposure": .average,
        "electrodermalActivity": .average,
        "bloodAlcoholContent": .average,
        "peakExpiratoryFlowRate": .average,
        "forcedVitalCapacity": .average,
        "forcedExpiratoryVolume1": .average,

        "vo2Max": .latest,
        "bodyTemperature": .latest,
        "skinTemperature": .latest,
        "basalBodyTemperature": .latest,
        "sixMinuteWalkTestDistance": .latest,
        "appleWalkingSteadiness": .latest,
    ]

    static func jsonString(
        from payload: AppleHealthPayload,
        encoder: JSONEncoder = .appleHealth
    ) throws -> String? {
        let data = try encoder.encode(payload)
        let object = try JSONSerialization.jsonObject(with: data)
        guard let compactObject = compact(object),
              let prunedObject = prune(compactObject) else {
            return nil
        }
        let prunedData = try JSONSerialization.data(withJSONObject: prunedObject, options: [.sortedKeys])
        return String(data: prunedData, encoding: .utf8)
    }

    private static func rounded(_ value: Double) -> Double {
        switch Swift.abs(value) {
        case 100...:    return Darwin.round(value)
        case 1..<100:   return Darwin.round(value * 100) / 100
        case 0.001..<1: return Darwin.round(value * 10_000) / 10_000
        default:        return Darwin.round(value * 1_000_000) / 1_000_000
        }
    }

    static func prune(_ value: Any) -> Any? {
        switch value {
        case is NSNull:
            return nil
        case let string as String:
            return string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : string
        case let array as [Any]:
            let cleaned = array.compactMap(prune)
            return cleaned.isEmpty ? nil : cleaned
        case let object as [String: Any]:
            var cleaned: [String: Any] = [:]
            for key in object.keys.sorted() {
                if let v = prune(object[key]!) { cleaned[key] = v }
            }
            return cleaned.isEmpty ? nil : cleaned
        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return nil }
            return number
        default:
            return value
        }
    }

    private static func compact(_ value: Any, currentKey: String? = nil) -> Any? {
        switch value {
        case let object as [String: Any]:
            var result: [String: Any] = [:]
            for (key, nestedValue) in object {
                guard let compactValue = compact(nestedValue, currentKey: key) else { continue }
                if key == "value",
                   let num = compactValue as? NSNumber,
                   CFGetTypeID(num) != CFBooleanGetTypeID() {
                    result[key] = NSNumber(value: rounded(num.doubleValue))
                } else {
                    result[key] = compactValue
                }
            }
            return result.isEmpty ? nil : result

        case let array as [Any]:
            let compactedArray = array.compactMap { compact($0, currentKey: currentKey) }
            guard let currentKey,
                  let rule = aggregationRules[currentKey],
                  isTimedValueArray(compactedArray) else {
                return compactedArray.isEmpty ? nil : compactedArray
            }
            return aggregateTimedValues(compactedArray, with: rule)

        default:
            return value
        }
    }

    private static func isTimedValueArray(_ array: [Any]) -> Bool {
        guard !array.isEmpty else { return false }
        return array.allSatisfy { element in
            guard let dict = element as? [String: Any] else { return false }
            return dict["date"] is String && dict["value"] is NSNumber
        }
    }

    private static func aggregateTimedValues(_ array: [Any], with rule: AggregationRule) -> [Any] {
        guard !array.isEmpty else { return array }
        let items: [(date: String, value: Double)] = array.compactMap { element in
            guard let dict = element as? [String: Any],
                  let date = dict["date"] as? String,
                  let value = (dict["value"] as? NSNumber)?.doubleValue else { return nil }
            return (date, value)
        }
        guard !items.isEmpty else { return array }
        let latestDate = items.map(\.date).max() ?? items.last!.date

        let aggregatedValue: Double
        switch rule {
        case .sum:
            aggregatedValue = items.reduce(0) { $0 + $1.value }
        case .average:
            aggregatedValue = items.reduce(0) { $0 + $1.value } / Double(items.count)
        case .latest:
            aggregatedValue = items.max(by: { $0.date < $1.date })?.value ?? items.last!.value
        }

        return [["date": latestDate, "value": rounded(aggregatedValue)]]
    }
}

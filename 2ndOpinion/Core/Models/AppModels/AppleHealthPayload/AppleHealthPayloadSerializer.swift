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

    /// Aggregation strategy for high-frequency metrics to keep payload compact.
    private static let aggregationRules: [String: AggregationRule] = [
        // Totals for cumulative/day-sum metrics.
        "stepCount": .sum,
        "activeEnergy": .sum,
        "basalEnergy": .sum,
        "distanceWalkingRunning": .sum,
        "distanceCycling": .sum,
        "distanceSwimming": .sum,
        "distanceWheelchair": .sum,
        "distanceDownhillSnowSports": .sum,
        "flightsClimbed": .sum,
        "exerciseTime": .sum,
        "standingHours": .sum,
        "appleMoveTime": .sum,
        "appleStandHour": .sum,
        "pushCount": .sum,
        "nikeFuel": .sum,
        "mindfulSession": .sum,
        "sleepHoursByWakeDay": .latest,
        "swimmingStrokeCount": .sum,
        "inhalerUsage": .sum,
        "insulinDelivery": .sum,
        "numberOfAlcoholicBeverages": .sum,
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
        "numberOfTimesFallen": .sum,

        // Averages for noisy point-in-time streams.
        "heartRate": .average,
        "restingHeartRate": .average,
        "walkingHeartRateAverage": .average,
        "hrv": .average,
        "respiratoryRate": .average,
        "oxygenSaturation": .average,
        "walkingSpeed": .average,
        "runningSpeed": .average,
        "cyclingSpeed": .average,
        "cyclingCadence": .average,
        "cyclingPower": .average,
        "runningPower": .average,
        "physicalEffort": .average,
        "environmentalAudioExposure": .average,
        "headphoneAudioExposure": .average,
        "environmentalSoundReduction": .average,
        "sleepAnalysis": .average,
        "sleepChanges": .average,
        "walkingStepLength": .average,
        "walkingAsymmetryPercentage": .average,
        "walkingDoubleSupportPercentage": .average,
        "stairAscentSpeed": .average,
        "stairDescentSpeed": .average,
        "runningStrideLength": .average,
        "runningVerticalOscillation": .average,
        "runningGroundContactTime": .average,
        "cyclingFunctionalThresholdPower": .average,
        "peakExpiratoryFlowRate": .average,
        "forcedVitalCapacity": .average,
        "forcedExpiratoryVolume1": .average,
        "electrodermalActivity": .average,
        "uvExposure": .average,
        "waterTemperature": .average,
        "underwaterDepth": .average,
        "peripheralPerfusionIndex": .average,
        "atrialFibrillationBurden": .average,
        "heartRateRecoveryOneMinute": .average,
        "bloodAlcoholContent": .average,

        // Latest value for body/state-like metrics.
        "vo2Max": .latest,
        "bodyMass": .latest,
        "bodyMassIndex": .latest,
        "bodyFatPercentage": .latest,
        "waistCircumference": .latest,
        "height": .latest,
        "bloodPressureSystolic": .latest,
        "bloodPressureDiastolic": .latest,
        "glucose": .latest,
        "leanBodyMass": .latest,
        "bodyTemperature": .latest,
        "skinTemperature": .latest,
        "basalBodyTemperature": .latest,
        "appleWalkingSteadiness": .latest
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

    static func prune(_ value: Any) -> Any? {
        switch value {
        case is NSNull:
            return nil
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return normalized.isEmpty ? nil : string
        case let array as [Any]:
            let cleaned = array.compactMap(prune)
            return cleaned.isEmpty ? nil : cleaned
        case let object as [String: Any]:
            var cleaned: [String: Any] = [:]

            for key in object.keys.sorted() {
                guard let nested = object[key],
                      let cleanedValue = prune(nested) else {
                    continue
                }
                cleaned[key] = cleanedValue
            }

            return cleaned.isEmpty ? nil : cleaned
        case let bool as Bool:
            return bool
        case let number as NSNumber:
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
                result[key] = compactValue
            }
            return result

        case let array as [Any]:
            let compactedArray = array.compactMap { compact($0, currentKey: currentKey) }
            guard let currentKey,
                  let rule = aggregationRules[currentKey],
                  isTimedValueArray(compactedArray) else {
                return compactedArray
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
                  let value = (dict["value"] as? NSNumber)?.doubleValue else {
                return nil
            }
            return (date, value)
        }

        guard !items.isEmpty else { return array }
        let latestDate = items.map(\.date).max() ?? items[items.count - 1].date

        let aggregatedValue: Double
        switch rule {
        case .sum:
            aggregatedValue = items.reduce(0) { $0 + $1.value }
        case .average:
            aggregatedValue = items.reduce(0) { $0 + $1.value } / Double(items.count)
        case .latest:
            aggregatedValue = items
                .max(by: { $0.date < $1.date })?
                .value ?? items[items.count - 1].value
        }

        return [[
            "date": latestDate,
            "value": aggregatedValue
        ]]
    }
}

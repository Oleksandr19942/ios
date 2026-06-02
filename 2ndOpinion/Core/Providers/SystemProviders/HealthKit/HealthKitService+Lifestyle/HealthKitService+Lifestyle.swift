//
//  HealthKitService+Lifestyle.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitService {

    // MARK: - Alcohol

    func readBloodAlcoholContent() async {
        guard let type = HKObjectType.quantityType(forIdentifier: .bloodAlcoholContent) else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchHealthData(for: type) { [weak self] samples, _ in
                let mapped = (samples as? [HKQuantitySample])?.map {
                    (startDate: $0.startDate, bloodAlcoholContent: $0.quantity.doubleValue(for: HKUnit.percent()))
                } ?? []
                DispatchQueue.main.async {
                    self?.bloodAlcoholContentSamples = mapped
                    continuation.resume()
                }
            }
        }
    }

    func readNumberOfAlcoholicBeverages() async {
        guard let type = HKObjectType.quantityType(forIdentifier: .numberOfAlcoholicBeverages) else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchHealthData(for: type) { [weak self] samples, _ in
                let total = (samples as? [HKQuantitySample])?.reduce(0.0) {
                    $0 + $1.quantity.doubleValue(for: HKUnit.count())
                } ?? 0
                DispatchQueue.main.async {
                    self?.alcoholConsumptionType = AlcoholConsumptionTypes.getTypeByValue(total)
                    continuation.resume()
                }
            }
        }
    }

    func readNumberOfAlcoholicBeveragesSamples() async {
        await readQuantitySamples(typeIdentifier: .numberOfAlcoholicBeverages, hkUnit: .count()) { [weak self] in
            self?.numberOfAlcoholicBeveragesSamples = $0.map { (startDate: $0.0, numberOfAlcoholicBeverages: $0.1) }
        }
    }

    // MARK: - Audio / Environment

    func readEnvironmentalAudioExposure() async {
        await readQuantitySamples(typeIdentifier: .environmentalAudioExposure, hkUnit: .decibelAWeightedSoundPressureLevel()) { [weak self] in
            self?.environmentalAudioExposureSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readHeadphoneAudioExposure() async {
        await readQuantitySamples(typeIdentifier: .headphoneAudioExposure, hkUnit: .decibelAWeightedSoundPressureLevel()) { [weak self] in
            self?.headphoneAudioExposureSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readEnvironmentalSoundReduction() async {
        await readQuantitySamples(typeIdentifier: .environmentalSoundReduction, hkUnit: .decibelAWeightedSoundPressureLevel()) { [weak self] in
            self?.environmentalSoundReductionSamples = $0.map { (date: $0.0, decibels: $0.1) }
        }
    }

    func readEnvironmentalAudioExposureEvent() async {
        await executeSampleQuery(categoryTypeIdentifier: .environmentalAudioExposureEvent) { [weak self] in
            self?.environmentalAudioExposureEventSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readHeadphoneAudioExposureEvent() async {
        await executeSampleQuery(categoryTypeIdentifier: .headphoneAudioExposureEvent) { [weak self] in
            self?.headphoneAudioExposureEventSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    // MARK: - UV / Daylight

    func readUVExposure() async {
        await readQuantitySamples(typeIdentifier: .uvExposure, hkUnit: .count()) { [weak self] in
            self?.uvExposureSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readTimeInDaylight() async {
        await readQuantitySamples(typeIdentifier: .timeInDaylight, hkUnit: .minute()) { [weak self] in
            self?.timeInDaylightSamples = $0.map { ($0.0, $0.1) }
        }
    }

    // MARK: - Insulin

    func readInsulinDelivery() async {
        await readQuantitySamples(typeIdentifier: .insulinDelivery, hkUnit: .internationalUnit()) { [weak self] in
            self?.insulinDeliverySamples = $0.map { ($0.0, $0.1) }
        }
    }

    // MARK: - Hygiene

    func readToothbrushingEvent() async {
        await executeSampleQuery(categoryTypeIdentifier: .toothbrushingEvent) { [weak self] in
            self?.toothbrushingEventSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readHandwashingEvent() async {
        await executeSampleQuery(categoryTypeIdentifier: .handwashingEvent) { [weak self] in
            self?.handwashingEventSamples = $0.map { ($0.startDate, $0.endDate.timeIntervalSince($0.startDate)) }
        }
    }

    // MARK: - Reproductive Health

    func readMenstrualFlow() async {
        await executeSampleQuery(categoryTypeIdentifier: .menstrualFlow) { [weak self] in
            self?.menstrualFlowSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readIntermenstrualBleeding() async {
        await executeSampleQuery(categoryTypeIdentifier: .intermenstrualBleeding) { [weak self] in
            self?.intermenstrualBleedingSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readOvulationTestResult() async {
        await executeSampleQuery(categoryTypeIdentifier: .ovulationTestResult) { [weak self] in
            self?.ovulationTestResultSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readCervicalMucusQuality() async {
        await executeSampleQuery(categoryTypeIdentifier: .cervicalMucusQuality) { [weak self] in
            self?.cervicalMucusQualitySamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readSexualActivity() async {
        await executeSampleQuery(categoryTypeIdentifier: .sexualActivity) { [weak self] in
            self?.sexualActivitySamples = $0.map { sample in
                let protection = sample.metadata?[HKMetadataKeySexualActivityProtectionUsed] as? Bool ?? false
                return (sample.startDate, protection ? 1 : 0)
            }
        }
    }

    func readContraceptive() async {
        await executeSampleQuery(categoryTypeIdentifier: .contraceptive) { [weak self] in
            self?.contraceptiveSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readPregnancy() async {
        await executeSampleQuery(categoryTypeIdentifier: .pregnancy) { [weak self] in
            self?.pregnancySamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readPregnancyTestResult() async {
        await executeSampleQuery(categoryTypeIdentifier: .pregnancyTestResult) { [weak self] in
            self?.pregnancyTestResultSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readLactation() async {
        await executeSampleQuery(categoryTypeIdentifier: .lactation) { [weak self] in
            self?.lactationSamples = $0.map { ($0.startDate, $0.value) }
        }
    }

    func readInfrequentMenstrualCycles() async {
        await readCategorySamples(.infrequentMenstrualCycles) { [weak self] in self?.infrequentMenstrualCyclesSamples = $0 }
    }
    func readIrregularMenstrualCycles() async {
        await readCategorySamples(.irregularMenstrualCycles) { [weak self] in self?.irregularMenstrualCyclesSamples = $0 }
    }
    func readProgesteroneTestResult() async {
        await readCategorySamples(.progesteroneTestResult) { [weak self] in
            self?.progesteroneTestResultSamples = $0.map { (date: $0.date, result: $0.value) }
        }
    }
    func readPersistentIntermenstrualBleeding() async {
        await readCategorySamples(.persistentIntermenstrualBleeding) { [weak self] in self?.persistentIntermenstrualBleedingSamples = $0 }
    }
    func readProlongedMenstrualPeriods() async {
        await readCategorySamples(.prolongedMenstrualPeriods) { [weak self] in self?.prolongedMenstrualPeriodsSamples = $0 }
    }
    func readAppleWalkingSteadinessEvent() async {
        await readCategorySamples(.appleWalkingSteadinessEvent) { [weak self] in self?.appleWalkingSteadinessEventSamples = $0 }
    }

    // MARK: - Symptoms

    func readNumberOfTimesFallen() async {
        await readQuantitySamples(typeIdentifier: .numberOfTimesFallen, hkUnit: .count()) { [weak self] in
            self?.numberOfTimesFallenSamples = $0.map { ($0.0, $0.1) }
        }
    }

    func readAcne() async { await readSymptomCategory(.acne) { [weak self] in self?.acneSamples = $0 } }
    func readDrySkin() async { await readSymptomCategory(.drySkin) { [weak self] in self?.drySkinSamples = $0 } }
    func readAbdominalCramps() async { await readSymptomCategory(.abdominalCramps) { [weak self] in self?.abdominalCrampsSamples = $0 } }
    func readAppetiteChanges() async { await readSymptomCategory(.appetiteChanges) { [weak self] in self?.appetiteChangesSamples = $0 } }
    func readBladderIncontinence() async { await readSymptomCategory(.bladderIncontinence) { [weak self] in self?.bladderIncontinenceSamples = $0 } }
    func readBloating() async { await readSymptomCategory(.bloating) { [weak self] in self?.bloatingSamples = $0 } }
    func readBreastPain() async { await readSymptomCategory(.breastPain) { [weak self] in self?.breastPainSamples = $0 } }
    func readChestTightnessOrPain() async { await readSymptomCategory(.chestTightnessOrPain) { [weak self] in self?.chestTightnessOrPainSamples = $0 } }
    func readChills() async { await readSymptomCategory(.chills) { [weak self] in self?.chillsSamples = $0 } }
    func readConstipation() async { await readSymptomCategory(.constipation) { [weak self] in self?.constipationSamples = $0 } }
    func readCoughing() async { await readSymptomCategory(.coughing) { [weak self] in self?.coughingSamples = $0 } }
    func readDiarrhea() async { await readSymptomCategory(.diarrhea) { [weak self] in self?.diarrheaSamples = $0 } }
    func readDizziness() async { await readSymptomCategory(.dizziness) { [weak self] in self?.dizzinessSamples = $0 } }
    func readFainting() async { await readSymptomCategory(.fainting) { [weak self] in self?.faintingSamples = $0 } }
    func readFatigue() async { await readSymptomCategory(.fatigue) { [weak self] in self?.fatigueSamples = $0 } }
    func readFever() async { await readSymptomCategory(.fever) { [weak self] in self?.feverSamples = $0 } }
    func readGeneralizedBodyAche() async { await readSymptomCategory(.generalizedBodyAche) { [weak self] in self?.generalizedBodyAcheSamples = $0 } }
    func readHeadache() async { await readSymptomCategory(.headache) { [weak self] in self?.headacheSamples = $0 } }
    func readHeartburn() async { await readSymptomCategory(.heartburn) { [weak self] in self?.heartburnSamples = $0 } }
    func readShortnessOfBreath() async { await readSymptomCategory(.shortnessOfBreath) { [weak self] in self?.shortnessOfBreathSamples = $0 } }

    // MARK: - Private helpers

    private func readCategorySamples(
        _ identifier: HKCategoryTypeIdentifier,
        assignTo: @escaping ([(date: Date, value: Int)]) -> Void
    ) async {
        await executeSampleQuery(categoryTypeIdentifier: identifier) { samples in
            assignTo(samples.map { (date: $0.startDate, value: $0.value) })
        }
    }

    private func readSymptomCategory(
        _ identifier: HKCategoryTypeIdentifier,
        assignTo: @escaping ([(date: Date, severity: Int)]) -> Void
    ) async {
        await executeSampleQuery(categoryTypeIdentifier: identifier) { samples in
            assignTo(samples.map { (date: $0.startDate, severity: $0.value) })
        }
    }
}

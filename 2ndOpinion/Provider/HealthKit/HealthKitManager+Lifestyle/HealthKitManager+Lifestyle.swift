//
//  HealthKitManager+Lifestyle.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 28.01.2026.
//

import Foundation
import HealthKit

@MainActor
extension HealthKitManager {
    func readBloodAlcoholContent() async {
        guard let bloodAlcoholContentType = HKObjectType.quantityType(forIdentifier: .bloodAlcoholContent) else {
            return
        }
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            fetchHealthData(for: bloodAlcoholContentType) { samples, error in
                defer { continuation.resume() }
                
                guard let samples = samples as? [HKQuantitySample], error == nil else {
                    return
                }
                
                let bacSamples = samples.map { sample in
                    (startDate: sample.startDate, bloodAlcoholContent: sample.quantity.doubleValue(for: HKUnit.percent()))
                }
                
                DispatchQueue.main.async {
                    self.bloodAlcoholContentSamples = bacSamples
                }
            }
        }
    }
    
    func readNumberOfAlcoholicBeverages() async {
        await withCheckedContinuation { continuation in
            let type = HKObjectType.quantityType(forIdentifier: .numberOfAlcoholicBeverages)!
            fetchHealthData(for: type) { samples, error in
                var totalBeverages: Double = 0
                if let samples = samples as? [HKQuantitySample], error == nil {
                    let numberSamples = samples.map { $0.quantity.doubleValue(for: HKUnit.count()) }
                    totalBeverages = numberSamples.reduce(0, +)
                } else {
                    print("Error fetching alcoholic beverage data: \(error?.localizedDescription ?? "unknown")")
                }
                
                let alcoholType = AlcoholConsumptionTypes.getTypeByValue(totalBeverages)
                DispatchQueue.main.async {
                    self.alcoholConsumptionType = alcoholType
                }
                
                continuation.resume()
            }
        }
    }

    func readNumberOfAlcoholicBeveragesSamples() async {
        await readQuantitySamples(
            typeIdentifier: .numberOfAlcoholicBeverages,
            hkUnit: .count()
        ) { [weak self] result in
            self?.numberOfAlcoholicBeveragesSamples = result.map { (startDate: $0.0, numberOfAlcoholicBeverages: $0.1) }
        }
    }
    
    func readEnvironmentalAudioExposure() async {
        await readQuantitySamples(
            typeIdentifier: .environmentalAudioExposure,
            hkUnit: .decibelAWeightedSoundPressureLevel()
        ) { [weak self] result in
            self?.environmentalAudioExposureSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    func readHeadphoneAudioExposure() async {
        await readQuantitySamples(
            typeIdentifier: .headphoneAudioExposure,
            hkUnit: .decibelAWeightedSoundPressureLevel()
        ) { [weak self] result in
            self?.headphoneAudioExposureSamples = result.map { ($0.0, $0.1) }
        }
    }

    func readEnvironmentalSoundReduction() async {
        await readQuantitySamples(
            typeIdentifier: .environmentalSoundReduction,
            hkUnit: .decibelAWeightedSoundPressureLevel()
        ) { [weak self] result in
            self?.environmentalSoundReductionSamples = result.map { (date: $0.0, decibels: $0.1) }
        }
    }
    
    // MARK: - NEW: UV Exposure
    
    func readUVExposure() async {
        await readQuantitySamples(
            typeIdentifier: .uvExposure,
            hkUnit: .count()
        ) { [weak self] result in
            self?.uvExposureSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Time in Daylight
    
    func readTimeInDaylight() async {
        await readQuantitySamples(
            typeIdentifier: .timeInDaylight,
            hkUnit: .minute()
        ) { [weak self] result in
            self?.timeInDaylightSamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Insulin Delivery
    
    func readInsulinDelivery() async {
        await readQuantitySamples(
            typeIdentifier: .insulinDelivery,
            hkUnit: .internationalUnit()
        ) { [weak self] result in
            self?.insulinDeliverySamples = result.map { ($0.0, $0.1) }
        }
    }
    
    // MARK: - NEW: Hygiene Events
    
    func readToothbrushingEvent() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .toothbrushingEvent) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: eventType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.toothbrushingEventSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readHandwashingEvent() async {
        guard let eventType = HKObjectType.categoryType(forIdentifier: .handwashingEvent) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: eventType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.endDate.timeIntervalSince($0.startDate)) }
            DispatchQueue.main.async {
                self?.handwashingEventSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    // MARK: - NEW: Reproductive Health
    
    func readMenstrualFlow() async {
        guard let flowType = HKObjectType.categoryType(forIdentifier: .menstrualFlow) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: flowType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.menstrualFlowSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readIntermenstrualBleeding() async {
        guard let bleedingType = HKObjectType.categoryType(forIdentifier: .intermenstrualBleeding) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: bleedingType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.intermenstrualBleedingSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readOvulationTestResult() async {
        guard let testType = HKObjectType.categoryType(forIdentifier: .ovulationTestResult) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: testType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.ovulationTestResultSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readCervicalMucusQuality() async {
        guard let mucusType = HKObjectType.categoryType(forIdentifier: .cervicalMucusQuality) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: mucusType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.cervicalMucusQualitySamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readSexualActivity() async {
        guard let activityType = HKObjectType.categoryType(forIdentifier: .sexualActivity) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: activityType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { sample -> (Date, Int) in
                let protectionUsed = sample.metadata?[HKMetadataKeySexualActivityProtectionUsed] as? Bool ?? false
                return (sample.startDate, protectionUsed ? 1 : 0)
            }
            DispatchQueue.main.async {
                self?.sexualActivitySamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readContraceptive() async {
        guard let contraceptiveType = HKObjectType.categoryType(forIdentifier: .contraceptive) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: contraceptiveType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.contraceptiveSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readPregnancy() async {
        guard let pregnancyType = HKObjectType.categoryType(forIdentifier: .pregnancy) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: pregnancyType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.pregnancySamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readPregnancyTestResult() async {
        guard let testType = HKObjectType.categoryType(forIdentifier: .pregnancyTestResult) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: testType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.pregnancyTestResultSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }
    
    func readLactation() async {
        guard let lactationType = HKObjectType.categoryType(forIdentifier: .lactation) else { return }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )
        
        let query = HKSampleQuery(
            sampleType: lactationType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            
            let mapped = samples.map { ($0.startDate, $0.value) }
            DispatchQueue.main.async {
                self?.lactationSamples = mapped
            }
        }
        
        healthStore.execute(query)
    }

    func readInfrequentMenstrualCycles() async { await readCategorySamples(.infrequentMenstrualCycles) { [weak self] in self?.infrequentMenstrualCyclesSamples = $0 } }
    func readIrregularMenstrualCycles() async { await readCategorySamples(.irregularMenstrualCycles) { [weak self] in self?.irregularMenstrualCyclesSamples = $0 } }
    func readProgesteroneTestResult() async { await readCategorySamples(.progesteroneTestResult) { [weak self] in self?.progesteroneTestResultSamples = $0.map { (date: $0.date, result: $0.value) } } }
    func readPersistentIntermenstrualBleeding() async { await readCategorySamples(.persistentIntermenstrualBleeding) { [weak self] in self?.persistentIntermenstrualBleedingSamples = $0 } }
    func readProlongedMenstrualPeriods() async { await readCategorySamples(.prolongedMenstrualPeriods) { [weak self] in self?.prolongedMenstrualPeriodsSamples = $0 } }
    func readAppleWalkingSteadinessEvent() async { await readCategorySamples(.appleWalkingSteadinessEvent) { [weak self] in self?.appleWalkingSteadinessEventSamples = $0 } }
    func readEnvironmentalAudioExposureEvent() async { await readCategorySamples(.environmentalAudioExposureEvent) { [weak self] in self?.environmentalAudioExposureEventSamples = $0 } }
    func readHeadphoneAudioExposureEvent() async { await readCategorySamples(.headphoneAudioExposureEvent) { [weak self] in self?.headphoneAudioExposureEventSamples = $0 } }

    // MARK: - Symptoms

    func readNumberOfTimesFallen() async {
        await readQuantitySamples(
            typeIdentifier: .numberOfTimesFallen,
            hkUnit: .count()
        ) { [weak self] result in
            self?.numberOfTimesFallenSamples = result.map { ($0.0, $0.1) }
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

    private func readCategorySamples(
        _ identifier: HKCategoryTypeIdentifier,
        assignTo: @escaping ([(date: Date, value: Int)]) -> Void
    ) async {
        guard let categoryType = HKObjectType.categoryType(forIdentifier: identifier) else { return }
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: Date(), options: .strictStartDate)
        let query = HKSampleQuery(
            sampleType: categoryType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            let mapped = samples.map { (date: $0.startDate, value: $0.value) }
            DispatchQueue.main.async { assignTo(mapped) }
        }
        healthStore.execute(query)
    }

    private func readSymptomCategory(
        _ identifier: HKCategoryTypeIdentifier,
        assignTo: @escaping ([(date: Date, severity: Int)]) -> Void
    ) async {
        guard let categoryType = HKObjectType.categoryType(forIdentifier: identifier) else { return }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: Date(),
            options: .strictStartDate
        )

        let query = HKSampleQuery(
            sampleType: categoryType,
            predicate: predicate,
            limit: HKObjectQueryNoLimit,
            sortDescriptors: nil
        ) { _, samples, error in
            guard let samples = samples as? [HKCategorySample], error == nil else { return }
            let mapped = samples.map { (date: $0.startDate, severity: $0.value) }
            DispatchQueue.main.async { assignTo(mapped) }
        }

        healthStore.execute(query)
    }
}

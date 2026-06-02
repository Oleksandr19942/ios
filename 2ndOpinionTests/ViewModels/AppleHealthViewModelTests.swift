//
//  AppleHealthViewModelTests.swift
//  2ndOpinionTests
//
//  Created by Unit Tests on 29.01.2026.
//

import XCTest
import SwiftData
import Amplify
@testable import _ndOpinion

@MainActor
final class AppleHealthViewModelTests: XCTestCase {

    private var sut: AppleHealthViewModel!
    private var mockUserViewModel: UserViewModel!
    private var mockUserRepository: MockUserRepository!

    override func setUp() async throws {
        try await super.setUp()
        mockUserRepository = MockUserRepository()
        let (chatVM, networkMonitor) = createChatViewModelForTests()
        mockUserViewModel = UserViewModel(
            userRepository: mockUserRepository,
            chatViewModel: chatVM,
            networkMonitor: networkMonitor
        )
        sut = AppleHealthViewModel(userViewModel: mockUserViewModel)
    }

    override func tearDown() async throws {
        sut = nil
        mockUserViewModel = nil
        mockUserRepository = nil
        try await super.tearDown()
    }

    private func createChatViewModelForTests() -> (ChatViewModel, NetworkMonitor) {
        let container = createInMemoryModelContainer()
        let context = container.mainContext
        let networkMonitor = NetworkMonitor()
        return (ChatViewModel(modelContext: context, networkMonitor: networkMonitor), networkMonitor)
    }

    // MARK: - Initialization

    func testInit_DefaultValues() {
        XCTAssertFalse(sut.isSaving)
        XCTAssertFalse(sut.saveSuccess)
        XCTAssertNil(sut.errorMessage)
        XCTAssertNotNil(sut.healthManager)
        XCTAssertNotNil(sut.userViewModel)
    }

    // MARK: - saveAppleHealth

    func testSaveAppleHealth_NoUser_ReturnsFalse() async {
        mockUserViewModel.user = nil
        let result = await sut.saveAppleHealth()
        XCTAssertFalse(result)
    }

    func testSaveAppleHealth_ResetsIsSavingAfterCompletion() async {
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        XCTAssertFalse(sut.isSaving)
        _ = await sut.saveAppleHealth()
        XCTAssertFalse(sut.isSaving)
    }

    func testSaveAppleHealth_ChildAccount_ReturnsFalse() async {
        let childUser = TestDataFactory.createUserDataModel(id: "child-id", accountType: .child)
        mockUserViewModel.user = childUser
        let result = await sut.saveAppleHealth()
        XCTAssertFalse(result)
    }

    func testSaveAppleHealth_WithExplicitIsConnectedTrue_DoesNotCrash() async {
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        _ = await sut.saveAppleHealth(isConnected: true)
        XCTAssertFalse(sut.isSaving)
    }

    func testSaveAppleHealth_WithExplicitIsConnectedFalse_DoesNotCrash() async {
        let testUser = TestDataFactory.createUserDataModel(id: "test-user-id")
        mockUserViewModel.user = testUser
        _ = await sut.saveAppleHealth(isConnected: false)
        XCTAssertFalse(sut.isSaving)
    }

    // MARK: - HealthKitSyncPolicy

    func testSyncPolicy_ForcedMode_AlwaysAllows() {
        let userId = "user-123"
        XCTAssertTrue(HealthKitSyncPolicy.shouldSync(for: userId, mode: .forced))
        HealthKitSyncPolicy.recordSync(for: userId)
        XCTAssertTrue(HealthKitSyncPolicy.shouldSync(for: userId, mode: .forced))
        UserDefaults.standard.removeObject(forKey: HealthKitSyncPolicy.lastSyncKey(for: userId))
    }

    func testSyncPolicy_LaunchMode_BlocksWithinInterval() {
        let userId = "launch-user"
        HealthKitSyncPolicy.recordSync(for: userId)
        XCTAssertFalse(HealthKitSyncPolicy.shouldSync(for: userId, mode: .launch))
        UserDefaults.standard.removeObject(forKey: HealthKitSyncPolicy.lastSyncKey(for: userId))
    }

    func testSyncPolicy_LaunchMode_AllowsWithNoHistory() {
        let userId = "fresh-user-\(UUID().uuidString)"
        XCTAssertTrue(HealthKitSyncPolicy.shouldSync(for: userId, mode: .launch))
    }

    func testSyncPolicy_DailyMode_BlocksOnSameDay() {
        let userId = "daily-user"
        HealthKitSyncPolicy.recordSync(for: userId)
        XCTAssertFalse(HealthKitSyncPolicy.shouldSync(for: userId, mode: .daily))
        UserDefaults.standard.removeObject(forKey: HealthKitSyncPolicy.lastSyncKey(for: userId))
    }

    func testSyncPolicy_DailyMode_AllowsOnNewDay() {
        let userId = "yesterday-user"
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        UserDefaults.standard.set(yesterday, forKey: HealthKitSyncPolicy.lastSyncKey(for: userId))
        XCTAssertTrue(HealthKitSyncPolicy.shouldSync(for: userId, mode: .daily))
        UserDefaults.standard.removeObject(forKey: HealthKitSyncPolicy.lastSyncKey(for: userId))
    }

    func testSyncPolicy_RecordSync_SetsTimestamp() {
        let userId = "record-user"
        let before = Date()
        HealthKitSyncPolicy.recordSync(for: userId)
        let saved = UserDefaults.standard.object(forKey: HealthKitSyncPolicy.lastSyncKey(for: userId)) as? Date
        XCTAssertNotNil(saved)
        XCTAssertGreaterThanOrEqual(saved!, before)
        UserDefaults.standard.removeObject(forKey: HealthKitSyncPolicy.lastSyncKey(for: userId))
    }

    // MARK: - Payload Serialization

    func testPayloadSerializer_Prune_RemovesEmptyCollections() throws {
        let input: [String: Any] = [
            "heartRate": [],
            "stepCount": [["date": "2026-03-27T10:00:00Z", "value": 1200]],
            "notes": "   "
        ]
        let result = AppleHealthPayloadSerializer.prune(input) as? [String: Any]
        XCTAssertNil(result?["heartRate"])
        XCTAssertNil(result?["notes"])
        XCTAssertEqual((result?["stepCount"] as? [[String: Any]])?.count, 1)
    }

    func testPayloadSerializer_Prune_RemovesBooleanArtefacts() throws {
        let input: [String: Any] = [
            "stepCount": [["date": "2026-03-27T10:00:00Z", "value": NSNumber(value: 0.0)]],
            "distance": [["date": "2026-03-27T10:00:00Z", "value": NSNumber(value: 1500)]]
        ]
        let result = AppleHealthPayloadSerializer.prune(input) as? [String: Any]
        let steps = (result?["stepCount"] as? [[String: Any]])?.first
        let dist = (result?["distance"] as? [[String: Any]])?.first
        XCTAssertNil(steps)
        XCTAssertEqual(dist?["value"] as? NSNumber, NSNumber(value: 1500))
    }

    func testPayloadSerializer_JsonString_OmitsEmptyPayloadKeys() throws {
        let payload = AppleHealthPayload(
            workoutActivityType: [],
            workoutDuration: [],
            workoutDistance: [],
            workoutCalories: [],
            workoutAvgHeartRate: [],
            heartRate: [],
            restingHeartRate: [],
            walkingHeartRateAverage: [],
            hrv: [],
            oxygenSaturation: [],
            respiratoryRate: [],
            vo2Max: [],
            bloodPressureSystolic: [],
            bloodPressureDiastolic: [],
            peripheralPerfusionIndex: [],
            atrialFibrillationBurden: [],
            lowHeartRateEvents: [],
            highHeartRateEvents: [],
            irregularHeartRhythmEvents: [],
            lowCardioFitnessEvents: [],
            heartRateRecoveryOneMinute: [],
            activeEnergy: [],
            basalEnergy: [],
            stepCount: [TimedValue(date: Date(timeIntervalSince1970: 0), value: 42)],
            distanceWalkingRunning: [],
            exerciseTime: [],
            standingHours: [],
            appleMoveTime: [],
            appleStandHour: [],
            physicalEffort: [],
            flightsClimbed: [],
            pushCount: [],
            nikeFuel: [],
            height: [],
            bodyMass: [],
            leanBodyMass: [],
            bodyFatPercentage: [],
            waistCircumference: [],
            bodyMassIndex: [],
            bodyTemperature: [],
            skinTemperature: [],
            basalBodyTemperature: [],
            glucose: [],
            insulinDelivery: [],
            bloodAlcoholContent: [],
            numberOfAlcoholicBeverages: [],
            dietaryWater: [],
            dietaryEnergyConsumed: [],
            fiber: [],
            sodium: [],
            cholesterol: [],
            dietaryProtein: [],
            dietaryCarbohydrates: [],
            dietarySugar: [],
            dietaryFatTotal: [],
            dietaryFatSaturated: [],
            dietaryFatMonounsaturated: [],
            dietaryFatPolyunsaturated: [],
            dietaryCaffeine: [],
            dietaryVitaminA: [],
            dietaryVitaminB6: [],
            dietaryVitaminB12: [],
            dietaryVitaminC: [],
            dietaryVitaminD: [],
            dietaryVitaminE: [],
            dietaryVitaminK: [],
            dietaryThiamin: [],
            dietaryRiboflavin: [],
            dietaryNiacin: [],
            dietaryFolate: [],
            dietaryBiotin: [],
            dietaryPantothenicAcid: [],
            dietaryCalcium: [],
            dietaryIron: [],
            dietaryPotassium: [],
            dietaryMagnesium: [],
            dietaryZinc: [],
            dietaryPhosphorus: [],
            dietaryIodine: [],
            dietarySelenium: [],
            dietaryCopper: [],
            dietaryManganese: [],
            dietaryChromium: [],
            dietaryMolybdenum: [],
            dietaryChloride: [],
            forcedVitalCapacity: [],
            forcedExpiratoryVolume1: [],
            peakExpiratoryFlowRate: [],
            inhalerUsage: [],
            walkingSpeed: [],
            walkingStepLength: [],
            walkingAsymmetryPercentage: [],
            walkingDoubleSupportPercentage: [],
            stairAscentSpeed: [],
            stairDescentSpeed: [],
            sixMinuteWalkTestDistance: [],
            appleWalkingSteadiness: [],
            appleWalkingSteadinessEvent: [],
            runningSpeed: [],
            runningPower: [],
            runningStrideLength: [],
            runningVerticalOscillation: [],
            runningGroundContactTime: [],
            distanceCycling: [],
            cyclingSpeed: [],
            cyclingPower: [],
            cyclingFunctionalThresholdPower: [],
            cyclingCadence: [],
            swimmingStrokeCount: [],
            distanceSwimming: [],
            distanceDownhillSnowSports: [],
            distanceWheelchair: [],
            underwaterDepth: [],
            waterTemperature: [],
            sleepAnalysis: [],
            sleepChanges: [],
            sleepHoursByWakeDay: [],
            mindfulSession: [],
            electrodermalActivity: [],
            environmentalAudioExposure: [],
            headphoneAudioExposure: [],
            uvExposure: [],
            timeInDaylight: [],
            environmentalSoundReduction: [],
            environmentalAudioExposureEvent: [],
            headphoneAudioExposureEvent: [],
            toothbrushingEvent: [],
            handwashingEvent: [],
            menstrualFlow: [],
            intermenstrualBleeding: [],
            ovulationTestResult: [],
            cervicalMucusQuality: [],
            sexualActivity: [],
            contraceptive: [],
            pregnancy: [],
            pregnancyTestResult: [],
            lactation: [],
            infrequentMenstrualCycles: [],
            irregularMenstrualCycles: [],
            progesteroneTestResult: [],
            persistentIntermenstrualBleeding: [],
            prolongedMenstrualPeriods: [],
            numberOfTimesFallen: [],
            abdominalCramps: [],
            appetiteChanges: [],
            bladderIncontinence: [],
            bloating: [],
            breastPain: [],
            chestTightnessOrPain: [],
            chills: [],
            constipation: [],
            coughing: [],
            diarrhea: [],
            dizziness: [],
            fainting: [],
            fatigue: [],
            fever: [],
            generalizedBodyAche: [],
            headache: [],
            heartburn: [],
            shortnessOfBreath: [],
            acne: [],
            drySkin: []
        )

        let jsonString = try AppleHealthPayloadSerializer.jsonString(from: payload)
        let data = try XCTUnwrap(jsonString?.data(using: .utf8))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])

        XCTAssertNil(object["heartRate"])
        XCTAssertNotNil(object["stepCount"])
        XCTAssertEqual(object.count, 1)
    }
}

import Foundation
import Amplify

struct AILocalToolExecutionContext {
    let defaultUserId: String?
    let defaultChatId: String?
    let defaultOwnerId: String?
    let defaultMessageId: String?
    let defaultChatMessageIDs: [String]
}

struct AILocalToolExecutor {
    func execute(
        name: String,
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        switch name {
        case "ChangeAdditionInformation":
            return await changeAdditionInformation(
                argumentsJSONString: argumentsJSONString,
                context: context
            )
        case "SearchSpecialistClinic":
            return await searchSpecialistClinic(argumentsJSONString: argumentsJSONString)
        case "CreateSummaryInChat":
            return await createSummaryInChat(
                argumentsJSONString: argumentsJSONString,
                context: context
            )
        case "GetMedicalRecordById":
            return await getMedicalRecordById(argumentsJSONString: argumentsJSONString)
        case "GetMedicationById":
            return await getMedicationById(argumentsJSONString: argumentsJSONString)
        case "GetLatestAppleHealthRecords":
            return await getLatestAppleHealthRecords(
                argumentsJSONString: argumentsJSONString,
                context: context
            )
        case "SemanticSearch", "semanticSearch":
            return await semanticSearch(
                argumentsJSONString: argumentsJSONString,
                context: context
            )
        case "ScheduleFollowUpNotification":
            return await scheduleFollowUpNotification(
                argumentsJSONString: argumentsJSONString,
                context: context
            )
        case "CancelFollowUpNotification":
            return await cancelFollowUpNotification(
                argumentsJSONString: argumentsJSONString,
                context: context
            )
        default:
            return makeErrorJSON(
                code: "unsupported_tool",
                message: "Tool '\(name)' is not supported on mobile."
            )
        }
    }

    private func searchSpecialistClinic(argumentsJSONString: String) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        let specialty = stringValue(from: arguments["medicalSpecialty"] ?? arguments["specialistName"])
        let location = stringValue(from: arguments["location"])

        guard let specialty, !specialty.isEmpty,
              let location, !location.isEmpty else {
            return makeErrorJSON(
                code: "invalid_arguments",
                message: "medicalSpecialty and location are required. Use the user's actual location, and if it is unknown ask the user to provide it before calling this tool."
            )
        }

        let request = GraphQLRequest<String>(
            document: """
            query SearchSpecialistClinic($specialistName: String!, $location: String!) {
              searchSpecialistClinic(specialistName: $specialistName, location: $location)
            }
            """,
            variables: [
                "specialistName": specialty,
                "location": location
            ],
            responseType: String.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let payload):
                return normalizeSearchSpecialistClinicPayload(payload)
            case .failure(let error):
                return makeErrorJSON(code: "query_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func changeAdditionInformation(
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        let userId = normalizedUserId(
            candidate: arguments["userId"] as? String,
            fallback: context.defaultUserId
        )
        let parameterName = canonicalProfileFieldName(from: arguments["parameterName"] as? String)
        let parameterValue = stringValue(from: arguments["parameterValue"] ?? arguments["value"])
        let confirmed = boolValue(from: arguments["confirmed"]) ?? false

        guard confirmed else {
            return makeErrorJSON(
                code: "confirmation_required",
                message: "confirmed=true is required before updating a persistent profile field."
            )
        }
        guard let parameterName, !parameterName.isEmpty else {
            return makeErrorJSON(
                code: "invalid_arguments",
                message: "parameterName is required and must be a supported profile field."
            )
        }
        guard let parameterValue, !parameterValue.isEmpty else {
            return makeErrorJSON(
                code: "invalid_arguments",
                message: "parameterValue is required."
            )
        }
        guard let userId, !userId.isEmpty else {
            return makeErrorJSON(
                code: "auth_required",
                message: "Missing authenticated user context."
            )
        }

        let request = GraphQLRequest<String>(
            document: """
            mutation UpdateUserProfile($parameterName: String!, $parameterValue: String!, $userId: String!) {
              updateUserProfile(parameterName: $parameterName, parameterValue: $parameterValue, userId: $userId)
            }
            """,
            variables: [
                "parameterName": parameterName,
                "parameterValue": parameterValue,
                "userId": userId
            ],
            responseType: String.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                let payload: [String: Any] = [
                    "status": "ok",
                    "userId": userId,
                    "parameterName": parameterName,
                    "parameterValue": parameterValue,
                    "message": normalizeBackendMessage(response)
                ]
                return makeJSONString(payload)
            case .failure(let error):
                return makeErrorJSON(code: "mutation_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func createSummaryInChat(
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        let providedChatId = (arguments["chatId"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let defaultChatId = context.defaultChatId?.trimmingCharacters(in: .whitespacesAndNewlines)
        let chatId = defaultChatId?.isEmpty == false ? defaultChatId : providedChatId

        guard let chatId, !chatId.isEmpty else {
            return makeErrorJSON(code: "invalid_arguments", message: "chatId is required.")
        }

        var variables: [String: Any] = ["chatId": chatId]
        var messagesId = normalizedMessageIDs(from: context.defaultChatMessageIDs)
        if let explicitMessageIDs = stringArray(from: arguments["messagesId"]) {
            messagesId = mergeMessageIDs(primary: explicitMessageIDs, fallback: messagesId)
        }
        let defaultMessageId = context.defaultMessageId?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedMessageId = stringValue(from: arguments["messageId"])
            ?? (defaultMessageId?.isEmpty == false ? defaultMessageId : nil)
        if let messageId = resolvedMessageId, !messageId.isEmpty {
            messagesId = mergeMessageIDs(primary: [messageId], fallback: messagesId)
        }
        if let from = stringValue(from: arguments["from"]), isValidAWSDateTime(from) {
            variables["from"] = from
        }
        if let to = stringValue(from: arguments["to"]), isValidAWSDateTime(to) {
            variables["to"] = to
        }
        if !messagesId.isEmpty {
            variables["messagesId"] = messagesId
        }

        let request = GraphQLRequest<CreateSummaryInChatToolResponse>(
            document: """
            mutation createSummaryInChat($chatId: String!, $messagesId: [String], $from: AWSDateTime, $to: AWSDateTime) {
              createSummaryInChat(chatId: $chatId, messagesId: $messagesId, from: $from, to: $to) {
                id
                chatId
                from
                to
                title
                patientId
                patientName
                patientAge
                patientGender
                date
                incomplete
                chiefComplaint
                historyOfPresentIllness
                onset
                duration
                frequency
                locations
                sensaion
                timePattern
                saverity
                aggravatingFactors
                relievingFactors
                associatedSymptoms
                pastMedicalHistory
                medications
                allergies
                socialHistory
                familyHistory
                reviewOfSystems
                additionalComments
                vitals
                bloodPressure
                heartRate
                raspiratoryRate
                bodyTemperature
                oxygenSaturation
                weight
                labs
                imaging
                otherObjectiveData
                summaryOfKeyFindings
                primaryDiagnosis
                differentialDiagnoses
                referrals
                nonPharmacologicInterventions
                education
                safety
                createdAt
                owner
                updatedAt
              }
            }
            """,
            variables: variables,
            responseType: CreateSummaryInChatToolResponse.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                let summary = response.createSummaryInChat
                return makeJSONString(serializeSummary(summary))
            case .failure(let error):
                return makeJSONString([
                    "error": "mutation_failed",
                    "message": error.localizedDescription,
                    "details": String(describing: error)
                ])
            }
        } catch {
            return makeJSONString([
                "error": "unexpected",
                "message": error.localizedDescription,
                "details": String(describing: error)
            ])
        }
    }

    private func getMedicalRecordById(argumentsJSONString: String) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        guard let id = stringValue(from: arguments["id"] ?? arguments["medicalRecordId"]),
              !id.isEmpty else {
            return makeErrorJSON(code: "invalid_arguments", message: "id is required.")
        }

        do {
            let result = try await Amplify.API.query(request: .get(MedicalRecord.self, byId: id))
            switch result {
            case .success(let record):
                guard let record else {
                    let payload: [String: Any] = [
                        "error": "not_found",
                        "id": id
                    ]
                    return makeJSONString(payload)
                }
                return makeJSONString(serializeMedicalRecord(record))
            case .failure(let error):
                return makeErrorJSON(code: "query_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func getMedicationById(argumentsJSONString: String) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        guard let id = stringValue(from: arguments["id"] ?? arguments["medicationId"]),
              !id.isEmpty else {
            return makeErrorJSON(code: "invalid_arguments", message: "id is required.")
        }

        do {
            let result = try await Amplify.API.query(request: .get(Medication.self, byId: id))
            switch result {
            case .success(let medication):
                guard let medication else {
                    let payload: [String: Any] = [
                        "error": "not_found",
                        "id": id
                    ]
                    return makeJSONString(payload)
                }
                return makeJSONString(serializeMedication(medication))
            case .failure(let error):
                return makeErrorJSON(code: "query_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func getLatestAppleHealthRecords(
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        let userId = normalizedUserId(
            candidate: arguments["userId"] as? String,
            fallback: context.defaultUserId
        )
        let limit = normalizedAppleHealthLimit(from: arguments["limit"], defaultValue: 3)
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -60, to: Date()) ?? Date.distantPast

        guard let userId, !userId.isEmpty else {
            return makeErrorJSON(
                code: "auth_required",
                message: "Missing authenticated user context."
            )
        }

        let request = GraphQLRequest<AppleHealthToolListResponse>(
            document: """
            query ListAppleHealthByUserId($userId: ID!, $limit: Int) {
              listAppleHealthByUserIdAndCreatedAt(userId: $userId, limit: $limit, sortDirection: DESC) {
                items {
                  id
                  userId
                  isConnected
                  data
                  createdAt
                  updatedAt
                }
                nextToken
              }
            }
            """,
            variables: [
                "userId": userId,
                "limit": limit
            ],
            responseType: AppleHealthToolListResponse.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let response):
                let items = (response.listAppleHealthByUserIdAndCreatedAt?.items ?? [])
                    .filter { item in
                        guard let createdAtRaw = item?.createdAt,
                              let createdAt = parseISO8601Date(createdAtRaw) else {
                            return false
                        }
                        return createdAt >= cutoffDate
                    }
                    .compactMap(serializeAppleHealthItem)
                let payload: [String: Any] = [
                    "items": items,
                    "nextToken": response.listAppleHealthByUserIdAndCreatedAt?.nextToken ?? ""
                ]
                return makeJSONString(payload)
            case .failure(let error):
                return makeErrorJSON(code: "query_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func semanticSearch(
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        let arguments = parseArguments(argumentsJSONString)
        guard let query = stringValue(from: arguments["query"]),
              !query.isEmpty else {
            return makeErrorJSON(code: "invalid_arguments", message: "query is required.")
        }
        let userId = normalizedUserId(
            candidate: arguments["userId"] as? String,
            fallback: context.defaultUserId
        )
        guard let userId, !userId.isEmpty else {
            return makeErrorJSON(
                code: "auth_required",
                message: "Missing authenticated user context."
            )
        }

        var variables: [String: Any] = [
            "query": query,
            "userId": userId
        ]
        if let searchTypes = stringArray(from: arguments["searchTypes"]), !searchTypes.isEmpty {
            variables["searchTypes"] = searchTypes
        }

        let request = GraphQLRequest<String>(
            document: """
            query SemanticSearch($query: String!, $userId: String!, $searchTypes: [String]) {
              semanticSearch(query: $query, userId: $userId, searchTypes: $searchTypes)
            }
            """,
            variables: variables,
            responseType: String.self
        )

        do {
            let result = try await Amplify.API.query(request: request)
            switch result {
            case .success(let payload):
                return normalizeSemanticSearchPayload(payload)
            case .failure(let error):
                return makeErrorJSON(code: "query_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func scheduleFollowUpNotification(
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        let arguments = parseArguments(argumentsJSONString)

        guard let chatId = resolvedChatId(arguments: arguments, context: context) else {
            return makeErrorJSON(code: "invalid_arguments", message: "chatId is required.")
        }
        guard let subtitle = stringValue(from: arguments["subtitle"]) else {
            return makeErrorJSON(code: "invalid_arguments", message: "subtitle is required.")
        }
        guard let delayMinutes = followUpDelayMinutes(from: arguments["delayMinutes"]) else {
            return makeErrorJSON(
                code: "invalid_arguments",
                message: "delayMinutes must be an integer between 1 and 10080."
            )
        }

        let scheduledAtDate = Date().addingTimeInterval(TimeInterval(delayMinutes) * 60)
        let scheduledAt = iso8601String(from: scheduledAtDate)

        var variables: [String: Any] = [
            "chatId": chatId,
            "scheduledAt": scheduledAt,
            "subtitle": subtitle
        ]
        if let scenario = normalizedFollowUpScenario(from: arguments["scenario"]) {
            variables["scenario"] = scenario
        }
        if let chatTitle = stringValue(from: arguments["chatTitle"]) {
            variables["chatTitle"] = chatTitle
        }

        let request = GraphQLRequest<JSONValue>(
            document: """
            mutation ScheduleFollowUpNotification($chatId: String!, $scheduledAt: String!, $scenario: ScheduleFollowUpNotificationScenario, $subtitle: String!, $chatTitle: String) {
              scheduleFollowUpNotification(chatId: $chatId, scheduledAt: $scheduledAt, scenario: $scenario, subtitle: $subtitle, chatTitle: $chatTitle)
            }
            """,
            variables: variables,
            responseType: JSONValue.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                let rawScheduled = response.value(at: "scheduleFollowUpNotification")
                let notificationId = resolveFollowUpNotificationId(from: rawScheduled)
                if let notificationId, !notificationId.isEmpty {
                    UserDefaults.standard.setFollowUpNotificationId(notificationId, forChatId: chatId)
                }
                var payload: [String: Any] = [
                    "status": "scheduled",
                    "chatId": chatId,
                    "scheduledAt": scheduledAt
                ]
                if let scenario = variables["scenario"] as? String {
                    payload["scenario"] = scenario
                }
                if let notificationId, !notificationId.isEmpty {
                    payload["notificationId"] = notificationId
                }
                if let resolvedEntityId = resolveFollowUpEntityId(from: rawScheduled) {
                    payload["entityId"] = resolvedEntityId
                }
                return makeJSONString(payload)
            case .failure(let error):
                return makeErrorJSON(code: "mutation_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func cancelFollowUpNotification(
        argumentsJSONString: String,
        context: AILocalToolExecutionContext
    ) async -> String {
        let arguments = parseArguments(argumentsJSONString)

        guard let chatId = resolvedChatId(arguments: arguments, context: context) else {
            return makeErrorJSON(code: "invalid_arguments", message: "chatId is required.")
        }

        let storedNotificationId = UserDefaults.standard.followUpNotificationId(forChatId: chatId)
        guard let notificationId = stringValue(from: arguments["notificationId"]) ?? storedNotificationId else {
            let payload: [String: Any] = [
                "status": "no_active_notification",
                "chatId": chatId
            ]
            return makeJSONString(payload)
        }

        let request = GraphQLRequest<Bool?>(
            document: """
            mutation CancelFollowUpNotification($chatId: String!, $notificationId: String!) {
              cancelFollowUpNotification(chatId: $chatId, notificationId: $notificationId)
            }
            """,
            variables: [
                "chatId": chatId,
                "notificationId": notificationId
            ],
            responseType: Bool?.self
        )

        do {
            let result = try await Amplify.API.mutate(request: request)
            switch result {
            case .success(let response):
                let cancelled = response ?? false
                if cancelled, notificationId == storedNotificationId {
                    UserDefaults.standard.setFollowUpNotificationId(nil, forChatId: chatId)
                }
                let payload: [String: Any] = [
                    "status": cancelled ? "cancelled" : "not_cancelled",
                    "chatId": chatId,
                    "notificationId": notificationId,
                    "cancelled": cancelled
                ]
                return makeJSONString(payload)
            case .failure(let error):
                return makeErrorJSON(code: "mutation_failed", message: error.localizedDescription)
            }
        } catch {
            return makeErrorJSON(code: "unexpected", message: error.localizedDescription)
        }
    }

    private func parseArguments(_ json: String) -> [String: Any] {
        guard let data = json.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return [:]
        }
        return object
    }

    private func makeJSONString(_ object: Any) -> String {
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object),
              let string = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return string
    }

    private func normalizedUserId(candidate: String?, fallback: String?) -> String? {
        let value = candidate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let lowered = value.lowercased()
        if value.isEmpty
            || lowered == "unknown_user"
            || lowered == "unknown-user"
            || lowered == "unknown"
            || lowered == "user" {
            return fallback
        }
        return value
    }

    private func canonicalProfileFieldName(from rawValue: String?) -> String? {
        guard let rawValue else { return nil }
        let normalized = rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "_", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: " ", with: "")

        guard !normalized.isEmpty else { return nil }

        switch normalized {
        case "birthday", "dateofbirth", "dob":
            return "birthday"
        case "height":
            return "height"
        case "weight":
            return "weight"
        case "bloodtype":
            return "bloodType"
        case "gender":
            return "gender"
        case "ethnicity":
            return "ethnicity"
        case "smoking", "smokingstatus":
            return "smoking"
        case "alcohol", "alcoholconsumption":
            return "alcohol"
        case "sleep":
            return "sleep"
        case "activity", "activitylevel":
            return "activity"
        case "language":
            return "language"
        case "allergies":
            return "allergies"
        case "medicalconditions", "conditions":
            return "medicalConditions"
        case "medications":
            return "medications"
        default:
            return nil
        }
    }

    private func normalizeBackendMessage(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return raw }
        guard let object = jsonObject(from: trimmed) else { return trimmed }

        if let message = object["message"] as? String, !message.isEmpty {
            return message
        }
        if let updateUserProfile = object["updateUserProfile"] as? String, !updateUserProfile.isEmpty {
            return updateUserProfile
        }
        if let firstStringValue = object.values.first(where: { $0 is String }) as? String,
           !firstStringValue.isEmpty {
            return firstStringValue
        }
        return trimmed
    }

    private func normalizeSemanticSearchPayload(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return raw }

        if let object = jsonObject(from: trimmed),
           let wrapped = object["semanticSearch"] as? String,
           !wrapped.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let payload: [String: Any] = ["semanticSearch": wrapped]
            return makeJSONString(payload)
        }

        let payload: [String: Any] = ["semanticSearch": trimmed]
        return makeJSONString(payload)
    }

    private func normalizeSearchSpecialistClinicPayload(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return raw }

        if let object = jsonObject(from: trimmed),
           let wrapped = object["searchSpecialistClinic"] as? String {
            return normalizeClinicResultsString(wrapped)
        }

        return normalizeClinicResultsString(trimmed)
    }

    private func normalizeClinicResultsString(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            let payload: [String: Any] = ["clinics": []]
            return makeJSONString(payload)
        }

        if let clinics = jsonArray(from: trimmed) {
            let payload: [String: Any] = ["clinics": Array(clinics.prefix(3))]
            return makeJSONString(payload)
        }

        let payload: [String: Any] = ["searchSpecialistClinic": trimmed]
        return makeJSONString(payload)
    }

    private func jsonObject(from raw: String) -> [String: Any]? {
        guard let data = raw.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return object
    }

    private func jsonArray(from raw: String) -> [Any]? {
        guard let data = raw.data(using: .utf8),
              let array = try? JSONSerialization.jsonObject(with: data) as? [Any] else {
            return nil
        }
        return array
    }

    private func jsonValueIfPossible(from raw: String?) -> Any? {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty,
              let data = raw.data(using: .utf8) else {
            return nil
        }

        return try? JSONSerialization.jsonObject(with: data)
    }

    private func stringValue(from value: Any?) -> String? {
        switch value {
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return normalized.isEmpty ? nil : normalized
        case let bool as Bool:
            return bool ? "true" : "false"
        case let number as NSNumber:
            return number.stringValue
        case let array as [Any]:
            let values = array.compactMap { stringValue(from: $0) }
            return values.isEmpty ? nil : values.joined(separator: ", ")
        default:
            return nil
        }
    }

    private func stringArray(from value: Any?) -> [String]? {
        guard let array = value as? [Any] else {
            return nil
        }

        let normalized = array.compactMap { stringValue(from: $0) }
        return normalized.isEmpty ? nil : normalized
    }

    private func boolValue(from value: Any?) -> Bool? {
        switch value {
        case let bool as Bool:
            return bool
        case let number as NSNumber:
            return number.boolValue
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if normalized == "true" { return true }
            if normalized == "false" { return false }
            return nil
        default:
            return nil
        }
    }

    private func normalizedLimit(from value: Any?, defaultValue: Int) -> Int {
        let resolved: Int
        switch value {
        case let int as Int:
            resolved = int
        case let number as NSNumber:
            resolved = number.intValue
        case let string as String:
            resolved = Int(string.trimmingCharacters(in: .whitespacesAndNewlines)) ?? defaultValue
        default:
            resolved = defaultValue
        }
        return min(max(resolved, 1), 5)
    }

    private func normalizedAppleHealthLimit(from value: Any?, defaultValue: Int) -> Int {
        let resolved: Int
        switch value {
        case let int as Int:
            resolved = int
        case let number as NSNumber:
            resolved = number.intValue
        case let string as String:
            resolved = Int(string.trimmingCharacters(in: .whitespacesAndNewlines)) ?? defaultValue
        default:
            resolved = defaultValue
        }
        return min(max(resolved, 1), 200)
    }

    private func normalizedMessageIDs(from values: [String]) -> [String] {
        values
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func mergeMessageIDs(primary: [String], fallback: [String]) -> [String] {
        var merged: [String] = []
        var seen = Set<String>()

        for value in normalizedMessageIDs(from: primary) + normalizedMessageIDs(from: fallback) {
            if seen.insert(value).inserted {
                merged.append(value)
            }
        }

        return merged
    }

    private func makeErrorJSON(code: String, message: String) -> String {
        let payload: [String: Any] = [
            "error": code,
            "message": message
        ]
        return makeJSONString(payload)
    }

    private func serializeSummary(_ summary: SummeryInChat) -> [String: Any] {
        [
            "status": "ok",
            "id": summary.id,
            "chatId": summary.chatId,
            "title": summary.title ?? "",
            "createdAt": summary.createdAt?.iso8601String ?? ""
        ]
    }

    private func serializeMedicalRecord(_ record: MedicalRecord) -> [String: Any] {
        let attachments = (record.attachments ?? []).compactMap(serializeAttachment)
        return [
            "id": record.id,
            "userId": record.userId ?? "",
            "title": record.title ?? "",
            "reason": record.reason ?? "",
            "specialty": record.specialty ?? "",
            "notes": record.notes ?? "",
            "attachments": attachments,
            "createdAt": record.createdAt?.iso8601String ?? "",
            "updatedAt": record.updatedAt?.iso8601String ?? ""
        ]
    }

    private func serializeMedication(_ medication: Medication) -> [String: Any] {
        [
            "id": medication.id,
            "userId": medication.userId,
            "medicalRecord": medication.medicalRecord ?? "",
            "url": medication.url ?? "",
            "name": medication.name ?? "",
            "strength": medication.strength ?? "",
            "unit": medication.unit ?? "",
            "form": medication.form ?? "",
            "duration": medication.duration ?? "",
            "frequency": medication.frequency ?? "",
            "startDate": medication.startDate?.iso8601String ?? "",
            "endDate": medication.endDate?.iso8601String ?? "",
            "createdAt": medication.createdAt?.iso8601String ?? "",
            "updatedAt": medication.updatedAt?.iso8601String ?? ""
        ]
    }

    private func serializeAppleHealthItem(_ item: AppleHealthToolItem?) -> [String: Any]? {
        guard let item else { return nil }

        let data: Any
        if let parsed = jsonValueIfPossible(from: item.data) {
            data = prunedAppleHealthPayload(parsed) ?? [:]
        } else {
            data = item.data ?? ""
        }

        return [
            "id": item.id,
            "userId": item.userId ?? "",
            "isConnected": item.isConnected ?? false,
            "data": data,
            "createdAt": item.createdAt ?? "",
            "updatedAt": item.updatedAt ?? ""
        ]
    }

    private func prunedAppleHealthPayload(_ value: Any) -> Any? {
        switch value {
        case is NSNull:
            return nil
        case let string as String:
            let normalized = string.trimmingCharacters(in: .whitespacesAndNewlines)
            return normalized.isEmpty ? nil : string
        case let array as [Any]:
            let cleaned = array.compactMap(prunedAppleHealthPayload)
            return cleaned.isEmpty ? nil : cleaned
        case let object as [String: Any]:
            var cleaned: [String: Any] = [:]
            for key in object.keys.sorted() {
                guard let nested = object[key],
                      let cleanedValue = prunedAppleHealthPayload(nested) else {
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

    private func serializeAttachment(_ attachment: customFilesType?) -> [String: Any]? {
        guard let attachment else { return nil }

        return [
            "fileId": attachment.fileId ?? "",
            "link": attachment.link ?? "",
            "name": attachment.name ?? "",
            "thumbnail": attachment.thumbnail ?? "",
            "avatar": attachment.avatar ?? "",
            "type": attachment.type ?? "",
            "kind": attachment.kind?.rawValue ?? "",
            "informationType": attachment.informationType ?? "",
            "structuredInformation": attachment.structuredInformation ?? "",
            "description": attachment.description ?? ""
        ]
    }

    private func isValidAWSDateTime(_ value: String) -> Bool {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return false }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if formatter.date(from: normalized) != nil {
            return true
        }

        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: normalized) != nil
    }

    private func parseISO8601Date(_ value: String) -> Date? {
        let normalized = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return nil }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: normalized) {
            return date
        }

        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: normalized)
    }

    private func iso8601String(from date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    private func resolvedChatId(
        arguments: [String: Any],
        context: AILocalToolExecutionContext
    ) -> String? {
        let providedChatId = (arguments["chatId"] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let defaultChatId = context.defaultChatId?.trimmingCharacters(in: .whitespacesAndNewlines)
        let chatId = defaultChatId?.isEmpty == false ? defaultChatId : providedChatId
        guard let chatId, !chatId.isEmpty else { return nil }
        return chatId
    }

    private func followUpDelayMinutes(from value: Any?) -> Int? {
        let resolved: Int?
        switch value {
        case let int as Int:
            resolved = int
        case let number as NSNumber:
            resolved = number.intValue
        case let string as String:
            resolved = Int(string.trimmingCharacters(in: .whitespacesAndNewlines))
        default:
            resolved = nil
        }
        guard let resolved, (1...10080).contains(resolved) else { return nil }
        return resolved
    }

    private func normalizedFollowUpScenario(from value: Any?) -> String? {
        guard let raw = stringValue(from: value)?.lowercased() else { return nil }
        switch raw {
        case "completed_triage", "completed", "complete", "complete_triage":
            return "completed_triage"
        case "incomplete_triage", "incomplete", "interrupted", "interrupted_triage":
            return "incomplete_triage"
        default:
            return nil
        }
    }

    /// GraphQL schema declares `scheduleFollowUpNotification` as `String`, but the resolver
    /// may return either a notification id string or a scheduler record object at runtime.
    private func resolveFollowUpNotificationId(from rawValue: JSONValue?) -> String? {
        guard let rawValue else { return nil }

        if let stringId = nonEmptyString(from: rawValue) {
            return stringId
        }

        if let object = rawValue.asObject {
            return nonEmptyString(from: object["notificationId"])
                ?? nonEmptyString(from: object["id"])
        }

        return nil
    }

    private func resolveFollowUpEntityId(from rawValue: JSONValue?) -> String? {
        guard let object = rawValue?.asObject else { return nil }
        return nonEmptyString(from: object["entityId"])
            ?? nonEmptyString(from: object["chatId"])
    }

    private func nonEmptyString(from value: JSONValue?) -> String? {
        guard let trimmed = value?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }

    private func followUpRawValueDescription(_ value: JSONValue?) -> String {
        guard let value else { return "nil" }
        switch value {
        case .string(let string):
            return "string(\(string))"
        case .object(let object):
            return "object(keys: \(object.keys.sorted().joined(separator: ", ")))"
        case .null:
            return "null"
        case .boolean(let bool):
            return "boolean(\(bool))"
        case .number(let number):
            return "number(\(number))"
        case .array(let array):
            return "array(count: \(array.count))"
        }
    }
}

private struct CreateSummaryInChatToolResponse: Decodable {
    let createSummaryInChat: SummeryInChat
}

private struct AppleHealthToolListResponse: Decodable {
    let listAppleHealthByUserIdAndCreatedAt: AppleHealthToolItems?
}

private struct AppleHealthToolItems: Decodable {
    let items: [AppleHealthToolItem?]?
    let nextToken: String?
}

private struct AppleHealthToolItem: Decodable {
    let id: String
    let userId: String?
    let isConnected: Bool?
    let data: String?
    let createdAt: String?
    let updatedAt: String?
}

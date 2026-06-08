import Foundation

struct AILocalToolSchemaProvider {
    func makeTools() -> [[String: Any]] {
        [
            changeAdditionInformationTool(),
            searchSpecialistClinicTool(),
            createSummaryInChatTool(),
            getMedicalRecordByIdTool(),
            getMedicationByIdTool(),
            getLatestAppleHealthRecordsTool(),
            semanticSearchTool(),
            scheduleFollowUpNotificationTool(),
            cancelFollowUpNotificationTool()
        ]
    }

    private func changeAdditionInformationTool() -> [String: Any] {
        strictTool(
            name: "ChangeAdditionInformation",
            description: "Update a persistent user profile field only after the user explicitly confirms the change. The current authenticated user context is injected by the app.",
            properties: [
                "parameterName": [
                    "type": "string",
                    "enum": [
                        "birthday",
                        "height",
                        "weight",
                        "bloodType",
                        "gender",
                        "ethnicity",
                        "smoking",
                        "alcohol",
                        "alcoholConsumption",
                        "sleep",
                        "activity",
                        "activityLevel",
                        "language",
                        "allergies",
                        "medicalConditions",
                        "medications"
                    ]
                ],
                "parameterValue": [
                    "type": "string"
                ],
                "confirmed": [
                    "type": "boolean"
                ]
            ],
            required: ["parameterName", "parameterValue", "confirmed"]
        )
    }

    private func createSummaryInChatTool() -> [String: Any] {
        strictTool(
            name: "CreateSummaryInChat",
            description: "Create a clinical summary for the current chat when the user asks for a conclusion/summary/recommendations, when user intent indicates they want to finalize the case, OR when the conversation already contains enough information to support a condition-specific conclusion. Do not rely on exact trigger phrases; use intent and conversation state. Determine completeness dynamically from the user's current complaint and the information required for that specific complaint, considering clinical risk and decision context. Do not use a fixed hardcoded field checklist. If enough information is already collected, call this tool and provide a concrete conclusion with actionable next steps; do not end the medical dialog with generic fallback text instead of summarizing. If essential complaint-specific information is missing, ask targeted follow-up questions first and delay summary generation until the minimum safe and meaningful dataset is present. The current chat context is injected by the app, so chatId is optional unless a different chat is explicitly required.",
            properties: [
                "chatId": nullableStringProperty(),
                "messageId": nullableStringProperty(),
                "from": nullableStringProperty(),
                "to": nullableStringProperty(),
                "messagesId": nullableStringArrayProperty()
            ],
            required: ["chatId", "messageId", "from", "to", "messagesId"]
        )
    }

    private func searchSpecialistClinicTool() -> [String: Any] {
        strictTool(
            name: "SearchSpecialistClinic",
            description: "Find clinics or doctors for a requested medical specialty in a specific location. Always use the user's real location from known user context. Never invent, guess, or substitute a random location. If user location is not known, ask the user to provide their location first and do not call this tool until a concrete location is available. Use only for medical provider search.",
            properties: [
                "medicalSpecialty": [
                    "type": "string"
                ],
                "location": [
                    "type": "string"
                ]
            ],
            required: ["medicalSpecialty", "location"]
        )
    }

    private func getMedicalRecordByIdTool() -> [String: Any] {
        strictTool(
            name: "GetMedicalRecordById",
            description: "Fetch one exact medical record by id. Use only when the id is already known.",
            properties: [
                "id": [
                    "type": "string"
                ]
            ],
            required: ["id"]
        )
    }

    private func getMedicationByIdTool() -> [String: Any] {
        strictTool(
            name: "GetMedicationById",
            description: "Fetch one exact medication by id. Use only when the id is already known.",
            properties: [
                "id": [
                    "type": "string"
                ]
            ],
            required: ["id"]
        )
    }

    private func getLatestAppleHealthRecordsTool() -> [String: Any] {
        strictTool(
            name: "GetLatestAppleHealthRecords",
            description: "Fetch the user's Apple Health data. Each record contains up to 60 days of daily history for activity (stepCount, distanceWalkingRunning, activeEnergy, basalEnergy), heart (heartRate, hrv, oxygenSaturation, bloodPressure), body (bodyMass, height, bodyFatPercentage), sleep (sleepHoursByWakeDay — one entry per night), and up to 90 days of workout sessions (workoutActivityType, workoutDuration, workoutDistance, workoutCalories, workoutAvgHeartRate — activityType: running=37, cycling=13, walking=52, swimming=46, hiking=24, strength=50, HIIT=71). Always call this tool first when the user asks about their health, activity, sleep, steps, heart, workouts, recovery, or trends. When presenting results, read ALL entries in each array — do not cherry-pick only min/max values. Report the full picture: averages, trends, notable days. The current authenticated user context is injected by the app.",
            properties: [
                "limit": [
                    "type": ["integer", "null"]
                ]
            ],
            required: ["limit"]
        )
    }

    private func semanticSearchTool() -> [String: Any] {
        strictTool(
            name: "SemanticSearch",
            description: "Search within the user's own stored data such as medical records, messages, files, chat summaries, medications, and Apple Health. This is the local equivalent of the legacy semanticSearch tool. The current authenticated user context is injected by the app.",
            properties: [
                "query": [
                    "type": "string"
                ],
                "searchTypes": [
                    "type": ["array", "null"],
                    "items": [
                        "type": "string",
                        "enum": [
                            "MedicalRecord",
                            "ChatMessage",
                            "Note",
                            "File",
                            "SummaryInChat",
                            "Medication",
                            "AppleHealth"
                        ]
                    ]
                ]
            ],
            required: ["query", "searchTypes"]
        )
    }

    private func scheduleFollowUpNotificationTool() -> [String: Any] {
        strictTool(
            name: "ScheduleFollowUpNotification",
            description: """
            Schedule a single proactive Care Follow-Up notification for the CURRENT chat thread. The chat context is injected by the app. \
            Use ONLY for Health Concern conversations (symptom assessment / triage). \
            Do NOT call this tool when: the conversation is purely educational/informational; it is mental-health or crisis-adjacent; the user said they are fine or that symptoms resolved; the user opted out of notifications; the current LOCAL time is within sleeping hours (22:00–09:00); or a follow-up was already scheduled for this thread (max 1 per thread, and keep at least a 4-hour gap from other health notifications). \
            Choose the scenario: 'completed_triage' when a Summary was generated and you want to check on the user's status; 'incomplete_triage' when the assessment was started but no Summary exists and you want to invite the user to finish. \
            Set delayMinutes from the timing guidance (relative to now): incomplete + low risk = 30; incomplete + moderate/high = 15; completed (no monitoring) + low = 1440; completed (no monitoring) + moderate/high = 480; completed with explicit monitoring guidance = use that window. \
            The subtitle must be a calm, observational, low-pressure message built from: [soft opener] + [observational acknowledgement] + [gentle prompt/offer] + optional time anchor (e.g. "Just checking in — you mentioned feeling unwell earlier. How are you feeling now?"). Never use guilt, fear, pressure, fake intimacy, or any wording implying a diagnosis. \
            chatTitle should be the concise, thoughtfully chosen chat session title used as the notification title; pass null to let the app use the existing chat title.
            """,
            properties: [
                "scenario": [
                    "type": "string",
                    "enum": [
                        "completed_triage",
                        "incomplete_triage"
                    ]
                ],
                "delayMinutes": [
                    "type": "integer"
                ],
                "subtitle": [
                    "type": "string"
                ],
                "chatTitle": nullableStringProperty()
            ],
            required: ["scenario", "delayMinutes", "subtitle", "chatTitle"]
        )
    }

    private func cancelFollowUpNotificationTool() -> [String: Any] {
        strictTool(
            name: "CancelFollowUpNotification",
            description: """
            Cancel the pending Care Follow-Up notification previously scheduled for the CURRENT chat thread. The chat context is injected by the app. \
            Call this when a follow-up is no longer appropriate — for example the user resumed the conversation, continued the assessment, stated they feel fine, or indicated the symptoms resolved. \
            notificationId is optional: the app remembers the identifier of the last scheduled notification for this thread, so pass null unless you are cancelling a specific known identifier.
            """,
            properties: [
                "notificationId": nullableStringProperty()
            ],
            required: ["notificationId"]
        )
    }

    private func strictTool(
        name: String,
        description: String,
        properties: [String: Any],
        required: [String]
    ) -> [String: Any] {
        [
            "type": "function",
            "name": name,
            "description": description,
            "strict": true,
            "parameters": [
                "type": "object",
                "additionalProperties": false,
                "properties": properties,
                "required": required
            ]
        ]
    }

    private func nullableStringProperty() -> [String: Any] {
        [
            "type": ["string", "null"]
        ]
    }

    private func nullableStringArrayProperty() -> [String: Any] {
        [
            "type": ["array", "null"],
            "items": [
                "type": "string"
            ]
        ]
    }
}

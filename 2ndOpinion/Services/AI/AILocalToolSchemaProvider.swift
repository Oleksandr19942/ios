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
            semanticSearchTool()
        ]
    }

    private func changeAdditionInformationTool() -> [String: Any] {
        strictTool(
            name: "ChangeAdditionInformation",
            description: "Update a persistent user profile field only after the user explicitly confirms the change. The current authenticated user context is injected by the app.",
            properties: [
                "parameterName": [
                    "type": "string",
                    "description": "Profile field to update. Supported values include birthday, height, weight, bloodType, gender, ethnicity, smoking, alcohol, alcoholConsumption, sleep, activity, activityLevel, language, allergies, medicalConditions, medications."
                ],
                "parameterValue": [
                    "type": "string",
                    "description": "New field value. For multi-value fields, pass a single normalized string."
                ],
                "confirmed": [
                    "type": "boolean",
                    "description": "Must be true only after the user explicitly confirms they want this profile field updated."
                ]
            ],
            required: ["parameterName", "parameterValue", "confirmed"]
        )
    }

    private func createSummaryInChatTool() -> [String: Any] {
        strictTool(
            name: "CreateSummaryInChat",
            description: "Create a summary for the current chat. The current chat context is injected by the app, so chatId is optional unless a different chat is explicitly required.",
            properties: [
                "chatId": nullableStringProperty(description: "Optional explicit chat id. If omitted, the current chat id is used."),
                "messageId": nullableStringProperty(description: "Optional message id anchor for the summary."),
                "from": nullableStringProperty(description: "Optional ISO 8601 datetime lower bound."),
                "to": nullableStringProperty(description: "Optional ISO 8601 datetime upper bound."),
                "messagesId": nullableStringArrayProperty(description: "Optional list of message ids to summarize."),
                "ownerId": nullableStringProperty(description: "Optional owner id if required by the backend.")
            ],
            required: ["chatId", "messageId", "from", "to", "messagesId", "ownerId"]
        )
    }

    private func searchSpecialistClinicTool() -> [String: Any] {
        strictTool(
            name: "SearchSpecialistClinic",
            description: "Find clinics or doctors for a requested medical specialty in a specific location. Use only for medical provider search.",
            properties: [
                "medicalSpecialty": [
                    "type": "string",
                    "description": "Requested medical specialty, for example cardiologist, dermatologist, neurologist, gynecologist, or gastroenterologist."
                ],
                "location": [
                    "type": "string",
                    "description": "City, region, or country where the clinic search should be performed."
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
                    "type": "string",
                    "description": "Exact medical record id."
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
                    "type": "string",
                    "description": "Exact medication id."
                ]
            ],
            required: ["id"]
        )
    }

    private func getLatestAppleHealthRecordsTool() -> [String: Any] {
        strictTool(
            name: "GetLatestAppleHealthRecords",
            description: "Fetch the user's latest Apple Health snapshots. The current authenticated user context is injected by the app.",
            properties: [
                "limit": [
                    "type": ["integer", "null"],
                    "description": "Optional number of latest Apple Health records to return."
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
                    "type": "string",
                    "description": "Search query for the user's own stored data."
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
                    ],
                    "description": "Optional list of user data sources to search."
                ]
            ],
            required: ["query", "searchTypes"]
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

    private func nullableStringProperty(description: String) -> [String: Any] {
        [
            "type": ["string", "null"],
            "description": description
        ]
    }

    private func nullableStringArrayProperty(description: String) -> [String: Any] {
        [
            "type": ["array", "null"],
            "items": [
                "type": "string"
            ],
            "description": description
        ]
    }
}

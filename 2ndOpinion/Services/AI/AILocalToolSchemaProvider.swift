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
            description: "Update one profile field after explicit confirmation.",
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
            description: "Create a chat summary.",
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
            description: "Find clinics or doctors.",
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
            description: "Fetch one medical record by id.",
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
            description: "Fetch one medication by id.",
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
            description: "Fetch latest Apple Health snapshots.",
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
            description: "Search the user's stored data.",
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

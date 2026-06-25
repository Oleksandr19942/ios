//
//  SummeryInChatGraphQL.swift
//  2ndOpinion
//

import Foundation

enum SummeryInChatGraphQL {
    static let selectionSet = """
    id
    chatId
    title
    schemaVersion
    status
    patientId
    patientName
    date
    chiefComplaint
    confidence
    conditions {
      name
      probability
      careTier
      overview
      symptoms
      diagnosis
      treatment
      prognosis
    }
    createdAt
    owner
    updatedAt
    """

    static let getByIdDocument = """
    query GetSummeryInChat($id: ID!) {
      getSummeryInChat(id: $id) {
        \(selectionSet)
      }
    }
    """

    static let onCreateDocument = """
    subscription OnCreateSummeryInChat {
      onCreateSummeryInChat {
        \(selectionSet)
      }
    }
    """

    static let onUpdateDocument = """
    subscription OnUpdateSummeryInChat {
      onUpdateSummeryInChat {
        \(selectionSet)
      }
    }
    """
}

//
//  MockGraphQLAPI.swift
//  2ndOpinionTests
//
//  Created by AI Assistant on 04.02.2026.
//

import Amplify
@testable import _ndOpinion
import Foundation

final class MockGraphQLAPI: GraphQLMutating {
    private var responses: [ObjectIdentifier: Any] = [:]
    private var error: Error?
    private(set) var lastRequest: Any?
    private(set) var lastVariables: [String: Any]?

    func mutate<R: Decodable>(request: GraphQLRequest<R>) async throws -> GraphQLResponse<R> {
        lastRequest = request
        lastVariables = request.variables

        if let error = error {
            throw error
        }

        let key = ObjectIdentifier(R.self)
        if let response = responses[key] as? GraphQLResponse<R> {
            return response
        }

        throw NSError(domain: "MockGraphQLAPI", code: 1, userInfo: [NSLocalizedDescriptionKey: "No mock response for \(R.self)"])
    }

    func setResponse<R: Decodable>(_ response: GraphQLResponse<R>, for type: R.Type) {
        responses[ObjectIdentifier(type)] = response
    }

    func setError(_ error: Error) {
        self.error = error
    }
}

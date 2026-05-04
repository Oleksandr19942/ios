//
//  GraphQLAPIManager.swift
//  2ndOpinion
//
//  Created by AI Assistant on 04.02.2026.
//

import Amplify

protocol GraphQLMutating {
    func mutate<R: Decodable>(request: GraphQLRequest<R>) async throws -> GraphQLResponse<R>
}

struct AmplifyAPIClient: GraphQLMutating {
    func mutate<R: Decodable>(request: GraphQLRequest<R>) async throws -> GraphQLResponse<R> {
        try await Amplify.API.mutate(request: request)
    }
}

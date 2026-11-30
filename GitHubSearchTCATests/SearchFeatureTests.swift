//
//  SearchFeatureTests.swift
//  GitHubSearchTCA
//  
//  Created by mickey-wp on 2026/11/27
//  
//

import Foundation
import Testing
import ComposableArchitecture

@testable import GitHubSearchTCA

@MainActor
struct SearchFeatureTests {
    
    @Test("空文字や空白のみのときは検索を実行しない", arguments: ["", "   ", "\n"])
    func blankQueryDoesNotSearch(query: String) async {
        let service = StubSearchRepositoryService()
        let store = TestStore(initialState: SearchFeature.State(query: query)) {
            SearchFeature(searchRepositoryService: service)
        }
        
        await store.send(.searchSubmitted)
        #expect(service.callCount == 0)
    }
    
    @Test("検索成功時に viewState が loading から success に遷移する")
    func successUpdatesState() async {
        let service = StubSearchRepositoryService(
            result: .success(SearchRepositoryResponse(items: [sampleRepository]))
        )
        let store = TestStore(initialState: SearchFeature.State(query: "swift")) {
            SearchFeature(searchRepositoryService: service)
        }
        
        await store.send(.searchSubmitted) {
            $0.viewState = .loading
        }
        
        await store.receive(\.searchResponse) {
            $0.viewState = .success([
                ContentsDetail(
                    iconImageUrl: URL(string: "https://avatars.githubusercontent.com/u/9919?v=4")!,
                    title: "swift",
                    language: "Swift",
                    star: 10,
                    description: "desc",
                    url: "https://github.com/apple/swift"
                )
            ])
        }
        #expect(service.callCount == 1)
    }
    
    @Test("検索失敗時に viewState が loading から failure に遷移する")
    func failureUpdatesState() async {
        let service = StubSearchRepositoryService(
            result: .failure(.responseError)
        )
        let store = TestStore(initialState: SearchFeature.State(query: "swift")) {
            SearchFeature(searchRepositoryService: service)
        }
        
        await store.send(.searchSubmitted) {
            $0.viewState = .loading
        }
        
        await store.receive(\.searchResponse) {
            $0.viewState = .failure("レスポンスエラー")
        }
        #expect(service.callCount == 1)
    }
}

// MARK: - SampleRepository & StubService

private let sampleRepository = Repository(
    id: 1,
    name: "swift",
    description: "desc",
    stargazersCount: 10,
    language: "Swift",
    htmlUrl: "https://github.com/apple/swift",
    owner: Owner(id: 11, avatarUrl: "https://avatars.githubusercontent.com/u/9919?v=4")
)

private final class StubSearchRepositoryService: SearchRepositoryServiceContract, @unchecked Sendable {
    let result: Result<SearchRepositoryResponse, APIServiceError>
    private(set) var callCount = 0
    
    init(result: Result<SearchRepositoryResponse, APIServiceError> = .failure(.responseError)) {
        self.result = result
    }
    
    func searchRepository(query: String) async -> Result<SearchRepositoryResponse, APIServiceError> {
        callCount += 1
        return result
    }
}

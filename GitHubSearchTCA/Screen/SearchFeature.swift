//
//  SearchFeature.swift
//  GitHubSearchTCA
//  
//  Created by mickey-wp on 2026/11/27
//  
//

import Foundation
import ComposableArchitecture

@Reducer
struct SearchFeature {
    
    @ObservableState
    struct State: Equatable {
        enum ViewState: Equatable {
            case idle
            case loading
            case success([ContentsDetail])
            case failure(String)
        }
        
        var query = ""
        var viewState: ViewState = .idle
    }
    
    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case searchSubmitted
        case searchResponse(Result<SearchRepositoryResponse, APIServiceError>)
    }
    
    private enum CancelID {
        case search
    }
    
    private let searchRepositoryService: SearchRepositoryServiceContract
    
    init(searchRepositoryService: SearchRepositoryServiceContract = SearchRepositoryService()) {
        self.searchRepositoryService = searchRepositoryService
    }
    
    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .binding:
                return .none
            
            case .searchSubmitted:
                let query = state.query.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !query.isEmpty else {
                    return .none
                }
                state.viewState = .loading
                
                return .run { [searchRepositoryService] send in
                    let result = await searchRepositoryService.searchRepository(query: query)
                    await send(.searchResponse(result))
                }
                .cancellable(id: CancelID.search, cancelInFlight: true)
                
            case .searchResponse(.success(let response)):
                let items = response.items.compactMap { res -> ContentsDetail? in
                    guard let url = URL(string: res.owner.avatarUrl) else {
                        return nil
                    }
                    return ContentsDetail(
                        iconImageUrl: url,
                        title: res.name,
                        language: res.language,
                        star: res.stargazersCount,
                        description: res.description,
                        url: res.htmlUrl
                    )
                }
                state.viewState = .success(items)
                return .none
                
            case .searchResponse(.failure(let error)):
                state.viewState = .failure(error.localizedDescription)
                return .none
            }
        }
    }
}

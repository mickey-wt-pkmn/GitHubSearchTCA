//
//  SearchView.swift
//  GitHubSearchTCA
//
//  Created by mickey-wp on 2026/11/27
//
//

import SwiftUI
import ComposableArchitecture

struct SearchView: View {
    @Bindable var store: StoreOf<SearchFeature>
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 24) {
                Text("GitHubSearch TCA")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                TextField("検索キーワードを入力", text: $store.query)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit {
                        store.send(.searchSubmitted)
                    }
            }
            ZStack {
                switch store.viewState {
                case .idle:
                    EmptyView()
                case .loading:
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.2)
                case .success(let items):
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(items, id: \.url) { item in
                                ContentsView(model: item)
                            }
                        }
                    }.scrollIndicators(.hidden)
                case .failure(let message):
                    Text(message)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
    }
}

#Preview {
    SearchView(
        store: Store(initialState: SearchFeature.State()) {
            SearchFeature()
        }
    )
}

//
//  SearchRepositoryResponse.swift
//  GitHubSearchTCA
//  
//  Created by mickey-wp on 2026/11/27
//  
//

import Foundation

struct SearchRepositoryResponse: Decodable {
    let items: [Repository]
}

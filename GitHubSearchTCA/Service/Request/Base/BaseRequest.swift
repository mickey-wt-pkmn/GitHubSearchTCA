//
//  BaseRequest.swift
//  GitHubSearchTCA
//  
//  Created by mickey-wp on 2026/11/27
//  
//

import Foundation

protocol BaseRequest: APIRequestType {}

extension BaseRequest {
    
    var baseURLString: String {
        return Environment.shared.baseURL
    }
}

//
//  GitHubApi.swift
//  RxSwiftVIPER
//
//  Created by 林　翼 on 2018/11/20.
//  Copyright © 2018年 Tsubasa Hayashi. All rights reserved.
//

import Foundation
import APIKit

final class GitHubApi {}

// MARK: API struct & Enums
extension GitHubApi {

    struct SearchRequest: GitHubRequest {

        static let pageSize = 100
        // GitHub's search API exposes at most 1,000 results per query.
        static let maximumPage = 1000 / pageSize

        // MARK: - Initialize
        let language: String
        let page: Int

        init(language: String = "Swift", page: Int) {
            self.language = language
            self.page = page
        }

        // MARK: - Request Type
        typealias Response = SearchRepositoriesResponse

        let method: HTTPMethod = .get
        let path: String = "/search/repositories"

        var parameters: Any? {
            var params = [String: Any]()
            params["q"] = language
            params["sort"] = "stars"
            params["page"] = "\(page)"
            params["per_page"] = SearchRequest.pageSize
            return params
        }
    }

}

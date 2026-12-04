//
//  ListInteractor.swift
//  RxSwiftVIPER
//
//  Created by 林　翼 on 2018/11/20.
//  Copyright © 2018年 Tsubasa Hayashi. All rights reserved.
//

import Foundation
import RxCocoa
import RxSwift
import Action
import APIKit

final class ListInteractor {

    // Inputs
    let seachActionTrigger = InputSubject<GitHubApi.SearchRequest>()

    // Outputs
    private let searchAction: Action<GitHubApi.SearchRequest, SearchRepositoriesResponse>
    let searchResponse: Observable<SearchRepositoriesResponse>
    let searchActionIsLoading: Observable<Bool>
    let searchActionError: Observable<NSError>

    private let disposeBag = DisposeBag()

    init(search: @escaping (GitHubApi.SearchRequest) -> Observable<SearchRepositoriesResponse> = {
        Session.shared.rx.send($0).asObservable()
    }) {

        self.searchAction = Action { request in
            return search(request).observeOn(MainScheduler.instance)
        }

        let _searchResponse = PublishRelay<SearchRepositoriesResponse>()
        self.searchResponse = _searchResponse.asObservable()

        self.searchActionIsLoading = searchAction.executing.distinctUntilChanged()
        self.searchActionError = searchAction.errors.flatMap { actionError -> Observable<NSError> in
            guard case .underlyingError(let error) = actionError else { return .empty() }
            if let sessionError = error as? SessionTaskError {
                switch sessionError {
                case .connectionError(let underlying), .requestError(let underlying), .responseError(let underlying):
                    return .just(underlying as NSError)
                }
            }
            return .just(error as NSError)
        }

        searchAction.elements.asObservable()
            .bind(to: _searchResponse)
            .disposed(by: disposeBag)

        seachActionTrigger.asObservable()
            .observeOn(MainScheduler.instance)
            .withLatestFrom(searchAction.enabled) { ($0, $1) }
            .filter { $0.1 }
            .map { $0.0 }
            .bind(to: searchAction.inputs)
            .disposed(by: disposeBag)
    }

}

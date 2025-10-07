//
//  ReposModels.swift
//  Sporty Test
//
//  Created by Ismail on 7.10.2025.
//

import GitHubAPI

/// Actions can be taken by the view
enum ReposViewAction {
    case repoTapped(GitHubMinimalRepository)
}

/// Actions can be taken by the view model
enum ReposViewModelAction {
    case viewRepo(GitHubMinimalRepository)
}

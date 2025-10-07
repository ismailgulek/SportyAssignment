//
//  ReposCoordinator.swift
//  Sporty Test
//
//  Created by Ismail on 7.10.2025.
//

import GitHubAPI
import MockLiveServer
import UIKit
import SwiftUI

/// Coordinator for repos view
final class ReposCoordinator {
    private let navigationController: UINavigationController
    private let gitHubAPI: GitHubAPI
    private let mockLiveServer: MockLiveServer
    private let organization: String
    private let viewModel: ReposViewModel

    init(navigationController: UINavigationController,
         gitHubAPI: GitHubAPI,
         mockLiveServer: MockLiveServer,
         organization: String) {
        self.navigationController = navigationController
        self.gitHubAPI = gitHubAPI
        self.mockLiveServer = mockLiveServer
        self.organization = organization

        viewModel = ReposViewModel(gitHubApi: gitHubAPI,
                                   mockLiveServer: mockLiveServer,
                                   organization: organization)
    }

    /// Activate the coordinator
    func start() {
        viewModel.callback = { [weak self] action in
            switch action {
            case .viewRepo(let repo):
                self?.navigateTo(repo)
            }
        }
    }

    /// Return a presentable view of the coordinator
    func toPresentable() -> UIViewController {
        UIHostingController(rootView: ReposView(viewModel: self.viewModel))
    }

    private func navigateTo(_ repo: GitHubMinimalRepository) {
        let controller = RepositoryViewController(
            minimalRepository: repo,
            gitHubAPI: gitHubAPI
        )
        navigationController.pushViewController(controller, animated: true)
    }
}

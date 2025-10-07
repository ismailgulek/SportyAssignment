//
//  ReposViewModel.swift
//  Sporty Test
//
//  Created by Ismail on 7.10.2025.
//

import GitHubAPI
import SwiftUICore
import MockLiveServer
import Combine

class ReposViewModel: ObservableObject {
    private let gitHubApi: GitHubAPI
    private let mockLiveServer: MockLiveServer
    @Published var organization: String
    @Published var repos: [GitHubMinimalRepository]

    /// Callback to be called when an action is taken from the view model
    public var callback: ((ReposViewModelAction) -> Void)?

    init(gitHubApi: GitHubAPI,
         mockLiveServer: MockLiveServer,
         organization: String,
         repos: [GitHubMinimalRepository] = []) {
        self.gitHubApi = gitHubApi
        self.mockLiveServer = mockLiveServer
        self.organization = organization
        self.repos = repos
    }

    @MainActor
    func loadData() async {
        do {
            repos = try await gitHubApi.repositoriesForOrganisation(organization)
        } catch {
            print("Error loading repositories: \(error)")
            if let error = error as? URLError, error.code == .cancelled {
                // this is a specific error for mocked requests
            } else {
                repos = []
            }
        }
    }

    func process(_ viewAction: ReposViewAction) {
        switch viewAction {
        case .repoTapped(let repo):
            callback?(.viewRepo(repo))
        }
    }
}

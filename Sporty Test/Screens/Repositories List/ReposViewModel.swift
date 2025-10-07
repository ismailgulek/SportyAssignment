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
    private var cancellables: [AnyCancellable] = []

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
            let newRepos = try await gitHubApi.repositoriesForOrganisation(organization)

            // remove all subscriptions just before setting the new repos
            cancellables.forEach { cancellable in
                cancellable.cancel()
            }
            cancellables.removeAll()

            repos = newRepos
            try await subscribeToRepoChanges()
        } catch {
            print("Error loading repositories: \(error)")
            if let error = error as? URLError, error.code == .cancelled {
                // this is a specific error for mocked requests
                // no need to change repos
            } else {
                repos = []
            }
        }
    }

    @MainActor
    private func subscribeToRepoChanges() async throws {
        // subscribe for the new ones
        for repo in repos {
            try await mockLiveServer.subscribeToRepo(repoId: repo.id, currentStars: repo.stargazersCount) { newStars in
                // updated repo with the new star count
                let newRepo = GitHubMinimalRepository(id: repo.id,
                                                      name: repo.name,
                                                      fullName: repo.fullName,
                                                      description: repo.description,
                                                      stargazersCount: newStars)
                // find the repo and replace
                if let index = self.repos.firstIndex(where: { $0.id == repo.id }) {
                    DispatchQueue.main.async {
                        self.repos[index] = newRepo
                    }
                }
            }
            .store(in: &cancellables)
        }
    }

    /// Method to process view actions
    func process(_ viewAction: ReposViewAction) {
        switch viewAction {
        case .repoTapped(let repo):
            callback?(.viewRepo(repo))
        }
    }
}

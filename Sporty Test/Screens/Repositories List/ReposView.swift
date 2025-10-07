//
//  RepositoriesView.swift
//  Sporty Test
//
//  Created by Ismail on 7.10.2025.
//

import SwiftUI
import GitHubAPI
import MockLiveServer

struct ReposView: View {
    @StateObject var viewModel: ReposViewModel
    @State private var showingAlert = false

    var body: some View {
        VStack {
            if viewModel.repos.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "nosign")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text("No results")
                            .font(.body)
                            .foregroundStyle(.primary)
                    }
                } else {
                    List(viewModel.repos) { repo in
                        VStack(alignment: .leading) {
                            HStack {
                                Text(repo.name)
                                    .font(.body)
                                    .bold()
                                Image(systemName: "star.fill")
                                    .font(.caption)
                                    .foregroundStyle(.yellow)
                                Text("\(repo.stargazersCount)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            if let description = repo.description {
                                Text(description)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onTapGesture {
                            viewModel.process(.repoTapped(repo))
                        }
                    }
                    .refreshable {
                        Task {
                            try await Task.sleep(for: .seconds(1))
                            await viewModel.loadData()
                        }
                    }
                }
        }
        .onAppear {
            Task {
                await viewModel.loadData()
            }
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.organization)
                    .bold()
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Change org") {
                    showingAlert.toggle()
                }
                .alert("", isPresented: $showingAlert) {
                    TextField("Organization", text: $viewModel.organization)
                    Button("OK") {
                        Task {
                            await viewModel.loadData()
                        }
                    }
                } message: {
                    Text("Change organization to:")
                }
            }
        }
    }
}

/// Mock session not to load actual data
private var mockSession: URLSession {
    class MockURLProtocol: URLProtocol {
        override class func canInit(with request: URLRequest) -> Bool {
            true
        }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest {
            request
        }
        override func startLoading() {
            client?.urlProtocol(self, didFailWithError: URLError(.cancelled))
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {

        }
    }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [MockURLProtocol.self]
    return URLSession(configuration: configuration)
}

/// Preview with mock repos
#Preview {
    let mockRepos = [
        GitHubMinimalRepository(id: 1,
                                name: "swift",
                                fullName: "",
                                description: "The Swift Programming Language",
                                stargazersCount: 69113),
        GitHubMinimalRepository(id: 2,
                                name: "example-package-deckofplayingcards",
                                fullName: "",
                                description: "Example package for use with the Swift Package Manager",
                                stargazersCount: 199)
    ]

    ReposView(viewModel: ReposViewModel(gitHubApi: GitHubAPI(urlSession: mockSession), mockLiveServer: MockLiveServer(), organization: "swiftlang", repos: mockRepos))
}

/// Preview with no data
#Preview {
    ReposView(viewModel: ReposViewModel(gitHubApi: GitHubAPI(urlSession: mockSession), mockLiveServer: MockLiveServer(), organization: "swiftlang", repos: []))
}

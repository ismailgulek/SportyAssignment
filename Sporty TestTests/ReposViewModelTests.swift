//
//  ReposViewModelTests.swift
//  Sporty TestTests
//
//  Created by Ismail on 7.10.2025.
//

import Testing
@testable import Sporty_Test
import GitHubAPI
import MockLiveServer
import Foundation

// some mock repos
let mockRepos = [GitHubMinimalRepository(id: 1, name: "A", fullName: "AAA", description: "AAAA", stargazersCount: 100),
                 GitHubMinimalRepository(id: 2, name: "B", fullName: "BBB", description: "BBBB", stargazersCount: 200)]

struct ReposViewModelTests {

    @Test func testInit() async throws {
        let model = ReposViewModel(gitHubApi: GitHubAPI(),
                                   mockLiveServer: MockLiveServer(),
                                   organization: "swiftlang",
                                   repos: mockRepos)

        #expect(model.repos == mockRepos)
    }

    @Test func testLoadData() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let mockSession = URLSession(configuration: configuration)

        let model = ReposViewModel(gitHubApi: GitHubAPI(urlSession: mockSession),
                                   mockLiveServer: MockLiveServer(),
                                   organization: "swiftlang")

        // at first repos must be empty
        #expect(model.repos.isEmpty)

        // load data
        await model.loadData()

        // check repos after loading
        #expect(model.repos == mockRepos)
    }

    @Test func testProcess() async throws {
        let model = ReposViewModel(gitHubApi: GitHubAPI(),
                                   mockLiveServer: MockLiveServer(),
                                   organization: "swiftlang",
                                   repos: mockRepos)

        model.callback = { action in
            switch action {
            case .viewRepo(let repo):
                #expect(repo == mockRepos.first)
            }
        }

        model.process(.repoTapped(mockRepos[0]))
    }

    @Test func testUpdates() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let mockSession = URLSession(configuration: configuration)

        let model = ReposViewModel(gitHubApi: GitHubAPI(urlSession: mockSession),
                                   mockLiveServer: MockLiveServer(),
                                   organization: "swiftlang")

        // at first repos must be empty
        #expect(model.repos.isEmpty)

        // load data
        await model.loadData()

        // get the initial start count
        let initialStarCount = mockRepos[0].stargazersCount

        try await Task.sleep(for: .seconds(1.5))

        let updatedStarCount = model.repos[0].stargazersCount

        #expect(updatedStarCount > initialStarCount)
    }

}

/// Equatable GitHub repository
extension GitHubMinimalRepository: @retroactive Equatable {
    public static func == (lhs: GitHubMinimalRepository, rhs: GitHubMinimalRepository) -> Bool {
        lhs.id == rhs.id
    }
}

/// Mock URL protocol to return `mockRepos`
private class MockURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let encoder = JSONEncoder()

        do {
            let data = try encoder.encode(mockRepos)
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!

            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {

    }
}

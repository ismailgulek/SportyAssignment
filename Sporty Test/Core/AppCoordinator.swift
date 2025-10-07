import GitHubAPI
import MockLiveServer
import UIKit

@MainActor
final class AppCoordinator {
    private let window: UIWindow
    private let gitHubAPI: GitHubAPI
    private let mockLiveServer: MockLiveServer

    init(window: UIWindow) {
        self.window = window
        gitHubAPI = GitHubAPI(authorisationToken: nil)
        mockLiveServer = MockLiveServer()
    }

    func start() {
        let navigationController = UINavigationController()
        let reposCoordinator = ReposCoordinator(navigationController: navigationController,
                                                gitHubAPI: gitHubAPI,
                                                mockLiveServer: mockLiveServer,
                                                organization: "swiftlang")
        navigationController.viewControllers = [reposCoordinator.toPresentable()]
        reposCoordinator.start()

        window.rootViewController = navigationController
        window.makeKeyAndVisible()
    }
}

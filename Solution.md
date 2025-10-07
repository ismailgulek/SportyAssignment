# Sporty Coding Challenge Solution Details

- Worked on MacOS 15.6.1 and Xcode 16.4. Spent almost 2 hours.
- I didn't use any AI tools on this assignment other than Xcode's auto completion.
- Items B, C, E, F and G are implemented.
- Mainly focused on item C because it seemed more comprehensive to do so and it was affecting the implementation for other items as well. Refactored repo list view with MVVM-C pattern.
- Item F was automatically fixed. There might be some different design approaches but I believe it's not very bad like this.

# Future Developments

Given the time constraints for the assigment, I couldn't find time for below items:

- I didn't touch the general view architecture of the project. ReposView is now SwiftUI but hosted inside a UIHostingController. Ideally the whole app could use SwiftUI.
- Implementation of Item B is far from perfect. I'd drive it through the view model if I had more time.
- I couldn't measure the performance of scrolling and the real time updates. Most probably they're not optimal.
- GitHubAPI and MockLiveServer are not very testable. I'd refactor them with protocol oriented approach.
- Unit tests for coordinators & UI tests in general.
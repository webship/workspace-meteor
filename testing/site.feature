Feature: The app answers, its accounts sign in, and its live data works
  As the owner of the app
  I want the page, the account menu, each default account and the task list to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the default ones (cmd-tools-meteor-cli.sh --add-users); a scenario signs in by a handle of the
  # users registry in cucumber.js, so no password is written here. It passes on an app built with --install
  # --add-users (the test app of the step pack, a production build).

  @critical
  Scenario: The page answers, connected to its server, in production mode
    Given I am an anonymous user
    When I go to the homepage
    Then I should see "Sign in to see the tasks."
    And the app should be connected to the server
    And the app should run in production mode

  Scenario: An editor signs in through the account menu and out again
    Given I am an anonymous user
    And I go to the homepage
    When I log in as "editor" with the login form
    Then I should be logged in as "editor"
    When I log out
    Then I should not be logged in

  Scenario Outline: Each default account signs in with its role
    Given I am a logged in user with the "<user>" user
    Then I should be logged in as "<user>"
    And I should see "Your role: <user>"

    Examples:
      | user          |
      | administrator |
      | editor        |
      | viewer        |

  Scenario: A wrong password is refused
    Given I am an anonymous user
    When I go to the homepage
    And I log in with the username "viewer" and the password "not-the-right-one"
    Then I should see the account error message "Something went wrong. Please check your credentials."
    And I should not be logged in

  Scenario: A task added shows at once, the server keeps it, and it is deleted again
    Given I am a logged in user with the "editor" user
    When I wait for the data of the page
    And I fill in "New task" with "Webship test site task"
    And I press "Add task"
    Then I should see "Webship test site task"
    When I wait for the server to answer
    Then the page should hold 1 document of "tasks" with "text" "Webship test site task"
    When I press "Delete Webship test site task"
    And I wait for the server to answer
    Then I should not see "Webship test site task"

  Scenario: The server refuses a change a reader may not make
    Given I am a logged in user with the "viewer" user
    When I call the server method "tasks.insert" with:
      """
      ["Webship test by a reader"]
      """
    Then the server should refuse the call with "You may not change the tasks."

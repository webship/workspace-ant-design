Feature: The app answers, its menu leads to its pages, and its components work
  As the owner of the app
  I want the menu, a form, a table and a window to work
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The app has no accounts: a scenario opens a page of it. It passes on an app built with --install (the test app
  # of the step pack); for your own pages, change the labels, titles and data.

  @critical
  Scenario: The app answers with its menu and its first page
    Given I am on "/"
    Then "Sign up" should be the selected entry of the "Main menu" navigation menu
    And the "User name" form item should be required

  Scenario: The menu leads to a page in a submenu
    Given I am on "/"
    When I choose "Settings > Profile" in the "Main menu" navigation menu
    Then "Profile" should be the selected entry of the "Main menu" navigation menu
    And I should see "Your name and your picture."

  Scenario: The form reports what it needs
    Given I am on "/#/sign-up"
    When I press "Register"
    Then the "User name" form item should report "Please enter a user name."
    When I enter "ada" in the "User name" form item
    Then the "User name" form item should report no problem

  Scenario: The table sorts and filters
    Given I am on "/#/users"
    When I sort the "Team members" table by "Age"
    Then the "Team members" table should be sorted by "Age" in ascending order
    When I filter the "City" column of the "Team members" table by "London"
    Then every row of the "Team members" table should have "London" in the "City" column

  Scenario: A window opens and closes
    Given I am on "/#/windows"
    When I open the "Edit profile" window with the "Edit profile" button
    And I close the "Edit profile" window with Escape
    Then the "Edit profile" window should not be open

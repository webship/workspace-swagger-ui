Feature: The API docs demo shows its APIs, signs in and answers Try it out
  As the owner of the API docs demo project
  I want the docs page to load its APIs, sign in with the demo's accounts and send what I try out
  So that a build that came out broken is caught before anything else is tested

  # Placed by the workspace's testing setup as a starting point: it is yours to change.
  # The accounts are the demo's (cmd-tools-swagger-ui.sh --add-users), by handle in the users registry of cucumber.js.
  # It passes on a project built with --install --add-users.

  @critical
  Scenario: The docs page shows the Library API
    Given I am on the API docs
    Then the API title should be "Library API"
    And the API description format should be "OAS 3.1"
    And the operation "GET /books" should be listed

  Scenario: An API key signs in, and Try it out adds a book
    Given I am on the API docs
    When I authorize "ApiKeyAuth" as "editor"
    Then the operation "POST /books" should show a closed lock
    When I try out the operation "POST /books"
    And I execute the operation
    Then the shown response code should be 201
    And the shown response value "createdBy" should be "editor"

  Scenario: A query parameter narrows the list
    Given I am on the API docs
    When I try out the operation "GET /books"
    And I set the parameter "genre" to "history"
    And I execute the operation
    Then the shown response code should be 200
    And the shown request URL should contain "genre=history"
    And the shown response body should contain "Salt and Copper Roads"

  Scenario: The other API and its server variable
    Given I am on the API docs
    When I choose the API definition "Notes API"
    And I set the server variable "version" to "v2"
    And I execute the operation "GET /notes"
    Then the shown request URL should end with "/notes-api/v2/notes"

Feature: The API docs plugin on the dashboard
  Once the plugin is activated and installed, the sites folders offer the API docs demo builder and its check
  tool, each AI folder lists the items of its kind the plugin ships, and Settings lists the plugin.

  # Settings lists every plugin that was added; the package and what the plugin ships are on its own page.
  Scenario: Settings lists the plugin, and its own page names its package and what it ships
    Given I am on "/settings"
     Then I should see "API docs page"
     When I go to "/settings/plugin/swagger-ui"
     Then I should see "@webship.co/workspace-swagger-ui"
      And I should see "cmd-swagger-ui-project.sh"
      And I should see "cmd-tools-swagger-ui.sh"
      And I should see "swagger-ui-tester"

  Scenario: A sites folder offers the API docs demo builder
    Given I am on "/dev"
     Then "option[value='cmd-swagger-ui-project.sh']" should be attached

  # The AI folders are searched by name: with every plugin on, a folder lists more than one page of items.
  Scenario: The AI Agents folder lists the agents the plugin ships
    Given I am on "/ai-agents?q=swagger-ui-"
     Then I should see "swagger-ui-site-builder"
      And I should see "swagger-ui-tester"

  Scenario: The AI Skills folder lists the skill the plugin ships
    Given I am on "/ai-skills?q=swagger-ui-scenarios"
     Then I should see "swagger-ui-scenarios"

  Scenario: The AI Commands folder lists the command the plugin ships
    Given I am on "/ai-commands?q=swagger-ui-test"
     Then I should see "swagger-ui-test"

  Scenario: The AI Prompts folder lists the prompts the plugin ships
    Given I am on "/ai-prompts?q=swagger-ui-"
     Then I should see "swagger-ui-build-and-test"
      And I should see "swagger-ui-api-recipes"

Feature: The Meteor plugin on the dashboard
  Once the plugin is activated and installed, the sites folders offer the Meteor builder, each
  AI folder lists the items of its kind the plugin ships, and the Plugins page lists the plugin
  with its steps.

  # Settings lists every plugin that was added; the package and what the plugin ships are on its own page.
  Scenario: Settings lists the plugin, and its own page names its package and what it ships
    Given I am on "/settings"
     Then I should see "Meteor"
     When I go to "/settings/plugin/meteor"
     Then I should see "@webship.co/workspace-meteor"
      And I should see "cmd-meteor-project.sh"
      And I should see "meteor-site-builder"

  Scenario: A sites folder offers the Meteor builder
    Given I am on "/dev"
     Then "option[value='cmd-meteor-project.sh']" should be attached

  # The AI folders are searched by name: with every plugin on, a folder lists more than one page of items.
  Scenario: The AI Agents folder lists the agents the plugin ships
    Given I am on "/ai-agents?q=meteor-"
     Then I should see "meteor-site-builder"
      And I should see "meteor-tester"

  Scenario: The AI Skills folder lists the skill the plugin ships
    Given I am on "/ai-skills?q=meteor-scenarios"
     Then I should see "meteor-scenarios"

  Scenario: The AI Commands folder lists the command the plugin ships
    Given I am on "/ai-commands?q=meteor-test"
     Then I should see "meteor-test"

  Scenario: The AI Prompts folder lists the prompts the plugin ships
    Given I am on "/ai-prompts?q=meteor-"
     Then I should see "meteor-build-and-test"
      And I should see "meteor-scenarios-for-an-area"

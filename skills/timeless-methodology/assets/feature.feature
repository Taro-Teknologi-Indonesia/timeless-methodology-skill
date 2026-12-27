Feature: <use case name>
  As a <primary actor>
  I want to <goal>
  So that <value>

  Background:
    Given <precondition shared by every scenario, with concrete data>

  # --- Main Scenario ---

  Scenario: <happy path>
    When <actor's action>
    Then <verifiable outcome>
    And <resulting state>

  # --- Alternate Scenarios ---

  Scenario Outline: <same logic, different data>
    When <actor's action with "<input>">
    Then <outcome with "<result>">

    Examples:
      | input | result |
      | a     | b      |

  # --- Exception Scenarios ---

  Scenario: <what goes wrong>
    When <actor's action>
    Then <failure outcome>
    And <state that remains unchanged>

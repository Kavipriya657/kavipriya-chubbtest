Feature: Update Profile - AC-18 Display name format

  # Endpoint: PUT /api/profile (and reflected in the profile response)
  #
  # The profile exposes a derived "displayName". First and last name are derived
  # from the existing single "name" field by splitting on whitespace:
  #   - firstName = the first token
  #   - lastName  = the remaining tokens joined by a single space (may be empty)
  #
  # A format/sort preference field "displayNameFormat" selects the layout:
  #   - FIRST_LAST -> "firstName lastName"
  #   - LAST_FIRST -> "lastName, firstName"
  #
  # ASSUMPTIONS (please confirm during review):
  #   1. displayNameFormat defaults to FIRST_LAST when not supplied.
  #   2. displayName is a read-only derived value; clients never send it directly.
  #   3. When there is no last name (single-token name), displayName is just the
  #      firstName with no trailing comma in either format.

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-18.1 First and last name are derived from the single name field
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with name "Jane Doe"
    Then the derived firstName is "Jane"
    And the derived lastName is "Doe"

  Scenario Outline: AC-18.2 Display name is rendered according to the format preference
    Given the user is authenticated as "jane@example.com"
    And the user's name is "Jane Doe"
    When the displayNameFormat preference is "<format>"
    Then the displayName is "<displayName>"

    Examples:
      | format     | displayName |
      | FIRST_LAST | Jane Doe    |
      | LAST_FIRST | Doe, Jane   |

  Scenario: AC-18.3 Display name defaults to FIRST_LAST when no preference is supplied
    Given the user is authenticated as "jane@example.com"
    And the user's name is "Jane Doe"
    When no displayNameFormat preference is supplied
    Then the displayName is "Jane Doe"

  Scenario: AC-18.4 Multi-word last name is kept together
    Given the user is authenticated as "jane@example.com"
    And the user's name is "Jane Van Der Berg"
    When the displayNameFormat preference is "LAST_FIRST"
    Then the derived firstName is "Jane"
    And the derived lastName is "Van Der Berg"
    And the displayName is "Van Der Berg, Jane"

  Scenario Outline: AC-18.5 Single-token name has no last name and no trailing comma
    Given the user is authenticated as "jane@example.com"
    And the user's name is "Cher"
    When the displayNameFormat preference is "<format>"
    Then the derived lastName is empty
    And the displayName is "Cher"

    Examples:
      | format     |
      | FIRST_LAST |
      | LAST_FIRST |

  Scenario: AC-18.6 An invalid format preference is rejected
    Given the user is authenticated as "jane@example.com"
    When the displayNameFormat preference is "MIDDLE_FIRST"
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "displayNameFormat"

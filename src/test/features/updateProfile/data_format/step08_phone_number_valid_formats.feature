Feature: Update Profile - AC-14 Phone number accepts valid formats

  # Endpoint: PUT /api/profile
  # Accepted pattern: ^\+?[0-9 .\-()]{7,20}$

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario Outline: AC-14 Phone number accepts valid formats
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with phoneNumber "<phoneNumber>"
    Then the response status is 200 OK

    Examples:
      | phoneNumber      |
      | +1 555 999 8888  |
      | 5551234          |
      | (555) 123-4567   |
      | +44.20.7946.0958 |

  # Negative counterpart of AC-14 (see also step07 for the full invalid-pattern set)
  Scenario Outline: AC-14-N Phone number in a disallowed format is rejected
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with phoneNumber "<phoneNumber>"
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "phoneNumber"

    Examples:
      | phoneNumber       | note                     |
      | 555-CALL-NOW      | contains letters         |
      | 555_123_4567      | underscore not allowed   |
      | +1/555/999/8888   | slash not allowed        |

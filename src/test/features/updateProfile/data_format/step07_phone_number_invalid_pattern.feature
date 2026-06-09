Feature: Update Profile - AC-13 Phone number must match the accepted pattern

  # Endpoint: PUT /api/profile
  # Accepted pattern: ^\+?[0-9 .\-()]{7,20}$

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario Outline: AC-13 Phone number must match the accepted pattern
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with phoneNumber "<phoneNumber>"
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "phoneNumber" with message "phoneNumber must be 7-20 digits and may include + . - ( ) and spaces"

    Examples:
      | phoneNumber           | note                            |
      | 12345                 | too short (fewer than 7 chars)  |
      | 123456789012345678901 | too long (more than 20 chars)   |
      | +1 (555) abc-1234     | contains letters                |
      | 555#1234              | contains a disallowed character |

Feature: Update Profile - AC-17 Validation error response has a consistent structure

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-17 Validation error response has a consistent structure
    Given the user is authenticated as "jane@example.com"
    When a profile update fails validation
    Then the response body contains a "timestamp"
    And the response body contains "status" equal to 400
    And the response body contains "error" equal to "Bad Request"
    And the response body contains "message" equal to "Validation failed"
    And the response body contains a "fieldErrors" map keyed by field name

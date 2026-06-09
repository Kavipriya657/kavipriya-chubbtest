Feature: Update Profile - AC-10 Missing field is treated as required (no partial updates)

  # Endpoint: PUT /api/profile
  # Partial updates are intentionally not supported; all four fields are required.

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-10 Missing field is treated as required (no partial updates)
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update omitting the "address" field entirely
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "address"

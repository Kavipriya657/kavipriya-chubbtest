Feature: Update Profile - AC-15 Multiple validation errors are all reported

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-15 Multiple validation errors are all reported
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with a blank name and an invalid email
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "name"
    And the response fieldErrors contains "email"

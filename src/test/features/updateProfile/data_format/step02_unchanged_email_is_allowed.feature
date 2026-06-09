Feature: Update Profile - AC-06 Submitting the same (unchanged) email is allowed

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-06 Submitting the same (unchanged) email is allowed
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update keeping the email as "jane@example.com"
    Then the response status is 200 OK
    And the uniqueness check is not triggered for the user's own current email

  # Negative counterpart of AC-06
  Scenario: AC-06-N Keeping the same email does not bypass validation of the other fields
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update keeping the email as "jane@example.com" but with a blank name
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "name"
    And the profile is not modified

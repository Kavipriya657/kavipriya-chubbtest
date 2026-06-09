Feature: Update Profile - AC-08 Email comparison is case-insensitive against the current email

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-08 Email comparison is case-insensitive against the current email
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update changing the email to "JANE@EXAMPLE.COM"
    Then the response status is 200 OK
    And the uniqueness check is not triggered because it matches the user's current email ignoring case

  # Negative counterpart of AC-08
  Scenario: AC-08-N A different email that differs only by case from another user's email is rejected
    Given another user owns the email "bob@example.com"
    And the user is authenticated as "jane@example.com"
    When the user submits a profile update changing the email to "BOB@EXAMPLE.COM"
    Then the response status is 409 Conflict
    And the profile is not modified

Feature: Update Profile - AC-07 Email change is rejected when already used by another user

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-07 Email change is rejected when already used by another user
    Given another user owns the email "bob@example.com"
    And the user is authenticated as "jane@example.com"
    When the user submits a profile update changing the email to "bob@example.com"
    Then the response status is 409 Conflict
    And the response message is "Email already in use: bob@example.com"
    And the profile is not modified

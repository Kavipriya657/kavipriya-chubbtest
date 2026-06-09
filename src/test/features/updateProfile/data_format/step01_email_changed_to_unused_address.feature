Feature: Update Profile - AC-05 Email can be changed to a new, unused address

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-05 Email can be changed to a new, unused address
    Given the user is authenticated as "jane@example.com"
    And no other user owns the email "jane.new@example.com"
    When the user submits a profile update changing the email to "jane.new@example.com"
    Then the response status is 200 OK
    And the response body contains the updated email "jane.new@example.com"

  # Negative counterpart of AC-05
  Scenario: AC-05-N Email cannot be changed to an address already owned by another user
    Given another user owns the email "taken@example.com"
    And the user is authenticated as "jane@example.com"
    When the user submits a profile update changing the email to "taken@example.com"
    Then the response status is 409 Conflict
    And the response message is "Email already in use: taken@example.com"
    And the profile is not modified

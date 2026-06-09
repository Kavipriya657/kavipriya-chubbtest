Feature: Update Profile - AC-04 Response never exposes the password

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-04 Response never exposes the password
    Given the user is authenticated as "jane@example.com"
    When the user submits a valid profile update
    Then the response status is 200 OK
    And the response body does not contain the password or any sensitive field
    And the response body contains only: id, name, email, address, phoneNumber

  # Negative counterpart of AC-04
  Scenario: AC-04-N A "password" field in the request body cannot change the password (mass-assignment is ignored)
    Given the user is authenticated as "jane@example.com"
    When the user submits an otherwise valid profile update that also includes a "password" field
    Then the response status is 200 OK
    And the user's password is unchanged
    And the response body does not contain the password
    And the user can still authenticate with the original password "password123"

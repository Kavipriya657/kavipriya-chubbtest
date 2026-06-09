Feature: Update Profile - AC-02 Authenticated user updates their own profile successfully

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-02 Authenticated user updates their own profile successfully
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with:
      | name        | Jane Updated     |
      | email       | jane@example.com |
      | address     | 456 Oak Ave      |
      | phoneNumber | +1 555 999 8888  |
    Then the response status is 200 OK
    And the response body contains the updated name "Jane Updated"
    And the response body contains the updated address "456 Oak Ave"
    And the response body contains the updated phoneNumber "+1 555 999 8888"
    And the response body contains the user's id

  # Negative counterpart of AC-02
  Scenario: AC-02-N A rejected update returns an error body, not a profile
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with an invalid payload
    Then the response status is not 200 OK
    And the response body is an error structure, not a ProfileResponse
    And the response body does not contain an updated profile
    And the profile is not modified

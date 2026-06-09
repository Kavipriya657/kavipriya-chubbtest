Feature: Update Profile - AC-01 Unauthenticated request is rejected

  # Endpoint: PUT /api/profile
  # Identity is taken from the authenticated security principal, never from the
  # request body. All four fields (name, email, address, phoneNumber) are required.

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-01 Unauthenticated request is rejected
    Given the request has no authentication credentials
    When the user submits a profile update
    Then the response status is 401 Unauthorized
    And the profile is not modified

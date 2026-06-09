Feature: Update Profile - AC-03 Identity comes from the principal, not the request body

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-03 Identity comes from the principal, not the request body
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update whose body references a different user's id or email field
    Then only the authenticated user's profile ("jane@example.com") is updated
    And no other user's profile is affected

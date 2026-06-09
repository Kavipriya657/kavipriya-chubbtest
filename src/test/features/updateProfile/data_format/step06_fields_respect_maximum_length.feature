Feature: Update Profile - AC-12 Fields must respect maximum length

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario Outline: AC-12 Fields must respect maximum length
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with "<field>" exceeding <max> characters
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "<field>" with message "<message>"

    Examples:
      | field   | max | message                                |
      | name    | 100 | name must be at most 100 characters    |
      | email   | 255 | email must be at most 255 characters   |
      | address | 255 | address must be at most 255 characters |

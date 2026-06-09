Feature: Update Profile - AC-09 Required fields must not be blank

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario Outline: AC-09 Required fields must not be blank
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with "<field>" left blank
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "<field>" with message "<message>"
    And the profile is not modified

    Examples:
      | field       | message                 |
      | name        | name is required        |
      | email       | email is required       |
      | address     | address is required     |
      | phoneNumber | phoneNumber is required |

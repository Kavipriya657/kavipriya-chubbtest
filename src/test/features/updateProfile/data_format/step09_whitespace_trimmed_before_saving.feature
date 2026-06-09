Feature: Update Profile - AC-16 Leading and trailing whitespace is trimmed before saving

  # Endpoint: PUT /api/profile

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: AC-16 Leading and trailing whitespace is trimmed before saving
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update with:
      | name        |   Jane Trimmed     |
      | email       |   jane@example.com |
      | address     |   789 Pine Rd      |
      | phoneNumber |   +1 555 222 3333  |
    Then the response status is 200 OK
    And the stored name is "Jane Trimmed" with no surrounding whitespace
    And the stored address is "789 Pine Rd" with no surrounding whitespace
    And the stored email and phoneNumber are stored trimmed

  # Negative counterpart of AC-16
  Scenario Outline: AC-16-N A whitespace-only required field is rejected (treated as blank after trimming)
    Given the user is authenticated as "jane@example.com"
    When the user submits a profile update where "<field>" contains only whitespace
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "<field>" with message "<message>"
    And the profile is not modified

    Examples:
      | field       | message                 |
      | name        | name is required        |
      | address     | address is required     |
      | email       | email is required       |
      | phoneNumber | phoneNumber is required |

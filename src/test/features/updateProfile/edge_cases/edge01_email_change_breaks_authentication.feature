Feature: Update Profile - EDGE-01 Email change and authentication continuity (Risk R1)

  # Risk R1 (HIGH): email doubles as the HTTP Basic username. After a successful
  # email change, the client's old credentials no longer match, so the next
  # request is unauthenticated.
  # EXPECTED BEHAVIOR TO CONFIRM (assumption): the change succeeds, and
  # subsequent requests must use the NEW email as the username.

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |

  Scenario: EDGE-01.1 Old email credentials stop working after an email change
    Given the user is authenticated as "jane@example.com"
    When the user successfully changes the email to "jane.new@example.com"
    And a subsequent request is sent using the OLD username "jane@example.com"
    Then the response status is 401 Unauthorized

  Scenario: EDGE-01.2 New email credentials work after an email change
    Given the user is authenticated as "jane@example.com"
    When the user successfully changes the email to "jane.new@example.com"
    And a subsequent request is sent using the NEW username "jane.new@example.com" with the same password
    Then the response status is 200 OK
    And the returned profile email is "jane.new@example.com"

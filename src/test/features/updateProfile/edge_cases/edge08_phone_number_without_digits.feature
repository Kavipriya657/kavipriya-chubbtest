Feature: Update Profile - EDGE-08 Phone number with no digits (Risk R8)

  # Risk R8 (MEDIUM): the pattern ^\+?[0-9 .\-()]{7,20}$ does not require any
  # digits, so punctuation-only strings are accepted and stored as "valid"
  # phone numbers.
  # EXPECTED BEHAVIOR TO CONFIRM: a phone number must contain a minimum number
  # of actual digits.

  Background:
    Given a user "Jane Doe" exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario Outline: EDGE-08.1 Punctuation-only phone numbers are rejected
    When the user submits a profile update with phoneNumber "<phoneNumber>"
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "phoneNumber"

    Examples:
      | phoneNumber  | note                       |
      | ()-()-()     | no digits, only symbols    |
      | --------     | only dashes                |
      | (  )  (  )   | only spaces and brackets   |
      | ..........   | only dots                  |

  Scenario: EDGE-08.2 A phone number with too few digits is rejected
    When the user submits a profile update with phoneNumber "1-2-3"
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "phoneNumber"

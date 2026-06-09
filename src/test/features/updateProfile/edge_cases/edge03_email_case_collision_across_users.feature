Feature: Update Profile - EDGE-03 Email case-collision across users (Risk R3)

  # Risk R3 (HIGH): self-comparison uses equalsIgnoreCase, but cross-user
  # uniqueness uses existsByEmail(), whose case sensitivity depends on DB
  # collation. Two accounts could end up with emails differing only by case.
  # EXPECTED BEHAVIOR TO CONFIRM: uniqueness is enforced case-insensitively
  # across users.

  Background:
    Given a user "Bob Roe" exists with email "bob@example.com"
    And a user "Jane Doe" exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario Outline: EDGE-03.1 An email colliding (case-insensitively) with another user is rejected
    When the user submits a profile update changing the email to "<email>"
    Then the response status is 409 Conflict
    And the profile is not modified

    Examples:
      | email            |
      | bob@example.com  |
      | BOB@example.com  |
      | Bob@Example.Com  |
      | bob@EXAMPLE.COM  |

  Scenario: EDGE-03.2 The system never stores two users whose emails differ only by case
    Given the data store is inspected after any sequence of updates
    Then there are no two users whose emails are equal ignoring case

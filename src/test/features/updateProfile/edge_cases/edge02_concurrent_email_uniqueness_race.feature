Feature: Update Profile - EDGE-02 Concurrent email uniqueness race (Risk R2)

  # Risk R2 (HIGH): existsByEmail() + save() are not atomic. Two concurrent
  # updates to the same new email can both pass the check, then the second
  # violates the DB unique constraint. DataIntegrityViolationException is not
  # currently handled, producing a 500.
  # EXPECTED BEHAVIOR TO CONFIRM: the loser should get 409 Conflict with the
  # standard error body, never a 500 / stack trace.

  Background:
    Given two users exist:
      | name     | email             | password    |
      | Jane Doe | jane@example.com  | password123 |
      | Bob Roe  | bob@example.com   | password123 |
    And the email "shared@example.com" is not owned by anyone

  Scenario: EDGE-02.1 Two users concurrently claim the same new email
    Given user "jane@example.com" and user "bob@example.com" are authenticated
    When both submit a profile update changing the email to "shared@example.com" at the same time
    Then exactly one update succeeds with 200 OK
    And the other update fails with 409 Conflict
    And the failing response uses the standard error body (timestamp, status, error, message)
    And no response is a 500 Internal Server Error

  Scenario: EDGE-02.2 A direct unique-constraint violation is mapped to 409, not 500
    Given a unique-constraint violation occurs on the email column during save
    Then the response status is 409 Conflict
    And no stack trace or internal detail is exposed in the response body

Feature: Update Profile - EDGE-04 Email normalization on save (Risk R4)

  # Risk R4 (HIGH): the new email is only trimmed, not normalized. Changing the
  # case can lock a user out if the login lookup (findByEmail) is case-sensitive.
  # EXPECTED BEHAVIOR TO CONFIRM (assumption): email is normalized (e.g.
  # lowercased) consistently for both storage and login lookup.

  Background:
    Given a user "Jane Doe" exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario: EDGE-04.1 Email is normalized to a canonical form on save
    When the user submits a profile update with email "Jane.NEW@Example.COM"
    Then the response status is 200 OK
    And the stored email is the canonical normalized form "jane.new@example.com"

  Scenario: EDGE-04.2 Login still works after a case-only email change
    When the user changes the email to "JANE@EXAMPLE.COM"
    And a subsequent request authenticates with the normalized email "jane@example.com"
    Then the response status is 200 OK

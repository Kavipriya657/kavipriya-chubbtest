Feature: Update Profile - EDGE-06 Account enumeration via error messages (Risk R6)

  # Risk R6 (MEDIUM): the 409 "Email already in use: <email>" and 404
  # "No user found for: <email>" messages confirm whether an address belongs to
  # an account, enabling enumeration / privacy leakage.
  # EXPECTED BEHAVIOR TO DECIDE: use generic messages that do not confirm
  # existence, and/or rate-limit (see EDGE-11).

  Background:
    Given a user "Bob Roe" exists with email "bob@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario: EDGE-06.1 Conflict response does not enable enumeration
    When the user submits a profile update changing the email to "bob@example.com"
    Then the response status is 409 Conflict
    And the response message does not reveal that "bob@example.com" belongs to another account
    And the response does not echo the probed email back to the caller

  Scenario: EDGE-06.2 Probing many emails cannot reliably distinguish existing from non-existing accounts
    When an attacker submits updates probing a list of candidate emails
    Then the responses for existing and non-existing emails are indistinguishable in body and timing

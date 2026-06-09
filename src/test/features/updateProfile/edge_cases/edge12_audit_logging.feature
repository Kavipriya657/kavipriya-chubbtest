Feature: Update Profile - EDGE-12 Audit trail for profile changes (Risk R12)

  # Risk R12 (MEDIUM): an email change is effectively an identity change, yet
  # there is no record of who changed what and when. Forensics / compliance gap.
  # EXPECTED BEHAVIOR TO CONFIRM: profile changes (especially email) are audited.

  Background:
    Given a user "Jane Doe" exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario: EDGE-12.1 A successful email change emits an audit event
    When the user successfully changes the email to "jane.new@example.com"
    Then an audit record is created capturing actor, timestamp, old email and new email
    And the audit record does not contain the password or other sensitive secrets

  Scenario: EDGE-12.2 Other profile field changes are recorded
    When the user updates name, address or phoneNumber
    Then an audit record captures which fields changed

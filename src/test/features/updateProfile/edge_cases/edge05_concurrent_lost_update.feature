Feature: Update Profile - EDGE-05 Concurrent updates / lost update (Risk R5)

  # Risk R5 (MEDIUM): no optimistic locking (@Version). Concurrent edits to the
  # same profile silently overwrite each other (last-write-wins) with no
  # conflict detection.
  # EXPECTED BEHAVIOR TO DECIDE: either reject the stale write (409/412) or
  # explicitly accept and document last-write-wins.

  Background:
    Given a user "Jane Doe" exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario: EDGE-05.1 Two concurrent updates to the same profile
    Given two updates to the same profile are in flight based on the same original version
    When both are submitted concurrently
    Then the outcome is deterministic and documented
    And if optimistic locking is enabled the stale write fails with 409 Conflict (or 412 Precondition Failed)
    And no partial / mixed-field state results from interleaving

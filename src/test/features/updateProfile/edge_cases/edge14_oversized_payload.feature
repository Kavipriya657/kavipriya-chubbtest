Feature: Update Profile - EDGE-14 Oversized / abusive payload (Risk R14)

  # Risk R14 (LOW): no explicit max body size / nesting depth. A very large or
  # deeply nested JSON body could be a minor DoS vector; behavior currently
  # relies on server defaults.
  # EXPECTED BEHAVIOR TO CONFIRM: oversized bodies are rejected predictably.

  Background:
    Given a user exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario: EDGE-14.1 An excessively large request body is rejected before processing
    When the user submits a request body far larger than any valid payload
    Then the request is rejected with 413 Payload Too Large (or 400)
    And the server does not exhaust memory processing it

  Scenario: EDGE-14.2 A field far exceeding its max length is rejected by validation, not by failure
    When the user submits a name of, e.g., 1,000,000 characters
    Then the response status is 400 Bad Request
    And no 500 Internal Server Error is returned

Feature: Update Profile - EDGE-11 Rate limiting / brute-force protection (Risk R11)

  # Risk R11 (MEDIUM): stateless HTTP Basic auth with no throttling invites
  # credential stuffing and repeated email-enumeration probing (compounds R6).
  # EXPECTED BEHAVIOR TO CONFIRM: abusive request rates are throttled.

  Background:
    Given a user exists with email "jane@example.com"

  Scenario: EDGE-11.1 Repeated failed authentication attempts are throttled
    When many requests with wrong credentials are sent for "jane@example.com" in a short window
    Then further attempts are rejected with 429 Too Many Requests (or temporarily locked)

  Scenario: EDGE-11.2 High-volume update probing from one client is throttled
    When a single client sends an abusive volume of profile-update requests
    Then the client is rate-limited with 429 Too Many Requests

Feature: Update Profile - EDGE-16 CSRF assumption (Risk R16)

  # Risk R16 (LOW): CSRF is disabled. This is acceptable for a stateless HTTP
  # Basic API today, but becomes a real risk if cookie/session-based auth is
  # ever introduced.
  # EXPECTED BEHAVIOR TO CONFIRM: the stateless assumption holds.

  Scenario: EDGE-16.1 Authentication remains stateless (no ambient cookie/session credentials)
    Given the API authenticates each request via HTTP Basic
    When a profile update is made
    Then no session cookie is required or relied upon for authentication
    And the request cannot be driven by ambient browser credentials (CSRF is not applicable)

  Scenario: EDGE-16.2 Introducing cookie/session auth must re-enable CSRF protection
    Given a future change introduces cookie or session-based authentication
    Then CSRF protection must be re-enabled before that change ships

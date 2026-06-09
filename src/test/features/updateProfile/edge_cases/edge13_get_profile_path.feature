Feature: Update Profile - EDGE-13 GET /api/profile read path (Risk R13)

  # Risk R13 (LOW-MED): only the update path has ACs. The read path response
  # shape, and behavior when the principal no longer resolves to a user, are
  # uncovered.

  Background:
    Given a user "Jane Doe" exists with email "jane@example.com"

  Scenario: EDGE-13.1 Authenticated user reads their own profile
    Given the user is authenticated as "jane@example.com"
    When the user requests GET "/api/profile"
    Then the response status is 200 OK
    And the response body contains only: id, name, email, address, phoneNumber
    And the response body does not contain the password

  Scenario: EDGE-13.2 Unauthenticated read is rejected
    When an unauthenticated client requests GET "/api/profile"
    Then the response status is 401 Unauthorized

  Scenario: EDGE-13.3 Stale principal (user removed) yields a clean error
    Given the authenticated principal no longer maps to an existing user
    When the user requests GET "/api/profile"
    Then the response status is 404 Not Found
    And the response body follows the standard error structure

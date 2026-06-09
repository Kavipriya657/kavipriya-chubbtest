Feature: Update Profile - EDGE-10 Transport security (Risk R10)

  # Risk R10 (MEDIUM): HTTP Basic transmits base64-encoded credentials on every
  # request. Nothing in the config enforces HTTPS/HSTS, so credentials could be
  # intercepted if served over plain HTTP.
  # EXPECTED BEHAVIOR TO CONFIRM: the endpoint is only reachable over TLS.

  Scenario: EDGE-10.1 Plain HTTP requests are not served credentials in the clear
    Given the API is deployed behind a TLS-terminating gateway
    When a client attempts to reach "/api/profile" over plain HTTP
    Then the request is redirected to HTTPS or rejected
    And credentials are never accepted over an unencrypted channel

  Scenario: EDGE-10.2 HSTS is advertised on secure responses
    When a client makes a successful HTTPS request to "/api/profile"
    Then the response includes a Strict-Transport-Security header

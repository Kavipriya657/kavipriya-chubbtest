Feature: Update Profile - EDGE-07 Malformed request handling (Risk R7)

  # Risk R7 (MEDIUM): HttpMessageNotReadableException and
  # HttpMediaTypeNotSupportedException are not handled by GlobalExceptionHandler,
  # so malformed JSON or a non-JSON body yields a default error that does not
  # follow the standard {timestamp, status, error, message} structure.
  # EXPECTED BEHAVIOR TO CONFIRM: consistent error body for all bad input.

  Background:
    Given a user "Jane Doe" exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario: EDGE-07.1 Malformed JSON body is rejected with the standard error body
    When the user submits a request whose body is malformed JSON "{ \"name\": "
    Then the response status is 400 Bad Request
    And the response body follows the standard structure (timestamp, status, error, message)

  Scenario: EDGE-07.2 Empty request body is rejected cleanly
    When the user submits a request with an empty body
    Then the response status is 400 Bad Request
    And the response body follows the standard error structure

  Scenario: EDGE-07.3 Unsupported content type is rejected
    When the user submits a request with Content-Type "text/plain"
    Then the response status is 415 Unsupported Media Type
    And the response body follows the standard error structure

  Scenario: EDGE-07.4 A JSON array instead of an object is rejected cleanly
    When the user submits a request whose body is a JSON array
    Then the response status is 400 Bad Request
    And no 500 Internal Server Error is returned

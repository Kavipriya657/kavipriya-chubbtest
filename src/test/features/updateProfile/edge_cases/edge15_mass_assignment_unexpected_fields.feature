Feature: Update Profile - EDGE-15 Mass-assignment of unexpected fields (Risk R15)

  # Risk R15 (LOW-MED): today the request record exposes only 4 fields (safe),
  # and AC-04-N covers an injected "password". But unexpected fields such as
  # "id", "role" or "enabled" must never be bound, now or as the DTO grows.
  # EXPECTED BEHAVIOR TO CONFIRM: unexpected fields are ignored (or rejected),
  # never applied.

  Background:
    Given a user "Jane Doe" with id 1 exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario Outline: EDGE-15.1 Unexpected privileged fields in the body have no effect
    When the user submits an otherwise valid profile update that also includes "<field>" set to "<value>"
    Then the response status is 200 OK
    And the "<field>" is not changed on the user record
    And the response body still contains only: id, name, email, address, phoneNumber

    Examples:
      | field   | value            | note                          |
      | id      | 999              | must not reassign the record  |
      | role    | ADMIN            | must not escalate privilege   |
      | enabled | true             | must not toggle account state |
      | password| hacked-password  | covered also by AC-04-N       |

  Scenario: EDGE-15.2 The caller cannot update another user's record by spoofing id/email in the body
    When the user submits a profile update whose body sets id and email to another user's values
    Then only the authenticated user's record is updated
    And the other user's record is unchanged

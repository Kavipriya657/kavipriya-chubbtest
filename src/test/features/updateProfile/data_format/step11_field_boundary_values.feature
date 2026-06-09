Feature: Update Profile - Field boundary values (lower & upper limits)

  # Endpoint: PUT /api/profile
  #
  # Boundary value analysis for the constrained profile fields. For each field
  # the smallest and largest PERMISSIBLE value is accepted (200 OK), and the
  # value just OUTSIDE each limit is rejected (400 Bad Request).
  #
  # Constraints under specification (from UpdateProfileRequest):
  #   - name        : NotBlank, Size(max = 100)
  #   - email       : NotBlank, Email, Size(max = 255)
  #   - address     : NotBlank, Size(max = 255)
  #   - phoneNumber : NotBlank, Pattern ^\+?[0-9 .\-()]{7,20}$
  #
  # NOTE: For phoneNumber the {7,20} length applies to the characters AFTER the
  # optional leading "+", so "+" does not count toward the 7-20 limit.

  Background:
    Given a user "Jane Doe" exists with:
      | email       | jane@example.com         |
      | address     | 123 Main St, Springfield |
      | phoneNumber | +1 555 010 1234          |
      | password    | password123              |
    And the user is authenticated as "jane@example.com"

  # ---------------------------------------------------------------------------
  # Lower boundary - smallest permissible value is accepted
  # ---------------------------------------------------------------------------

  Scenario Outline: AC-19 Smallest permissible value is accepted
    When the user submits a profile update where "<field>" has the minimum permissible length of <minLength>
    Then the response status is 200 OK

    Examples:
      | field       | minLength | example         | note                                   |
      | name        | 1         | A               | 1 non-blank character                  |
      | address     | 1         | A               | 1 non-blank character                  |
      | email       | 6         | a@b.co          | shortest realistic valid email         |
      | phoneNumber | 7         | 5551234         | 7 chars in the allowed character set   |

  # ---------------------------------------------------------------------------
  # Lower boundary - just below the minimum is rejected
  # ---------------------------------------------------------------------------

  Scenario Outline: AC-20 Value just below the lower limit is rejected
    When the user submits a profile update where "<field>" is "<value>"
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "<field>" with message "<message>"

    Examples:
      | field       | value   | message                                                                  | note                          |
      | name        |         | name is required                                                         | blank (length 0)              |
      | address     |         | address is required                                                      | blank (length 0)              |
      | email       |         | email is required                                                        | blank (length 0)              |
      | phoneNumber | 555123  | phoneNumber must be 7-20 digits and may include + . - ( ) and spaces     | 6 chars (one below minimum 7) |

  # ---------------------------------------------------------------------------
  # Upper boundary - largest permissible value is accepted
  # ---------------------------------------------------------------------------

  Scenario Outline: AC-21 Largest permissible value is accepted
    When the user submits a profile update where "<field>" has the maximum permissible length of <maxLength>
    Then the response status is 200 OK

    Examples:
      | field       | maxLength | note                                              |
      | name        | 100       | exactly 100 characters                            |
      | address     | 255       | exactly 255 characters                            |
      | email       | 255       | a valid email exactly 255 characters long         |
      | phoneNumber | 20        | exactly 20 chars in the allowed set (e.g. digits) |

  # ---------------------------------------------------------------------------
  # Upper boundary - just above the maximum is rejected
  # ---------------------------------------------------------------------------

  Scenario Outline: AC-22 Value just above the upper limit is rejected
    When the user submits a profile update where "<field>" has length <length>
    Then the response status is 400 Bad Request
    And the response fieldErrors contains "<field>" with message "<message>"

    Examples:
      | field       | length | message                                                              | note                            |
      | name        | 101    | name must be at most 100 characters                                  | one over the 100 maximum        |
      | address     | 256    | address must be at most 255 characters                               | one over the 255 maximum        |
      | email       | 256    | email must be at most 255 characters                                 | one over the 255 maximum        |
      | phoneNumber | 21     | phoneNumber must be 7-20 digits and may include + . - ( ) and spaces | one over the 20-char maximum    |

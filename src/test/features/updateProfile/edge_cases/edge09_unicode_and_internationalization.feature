Feature: Update Profile - EDGE-09 Unicode & internationalization (Risk R9)

  # Risk R9 (MEDIUM): @Size counts UTF-16 code units (emoji / surrogate pairs
  # miscount against 100/255), and the proposed display-name split on whitespace
  # assumes "First Last", breaking for mononyms and family-name-first cultures.
  # EXPECTED BEHAVIOR TO CONFIRM: clearly defined handling of non-Latin input.

  Background:
    Given a user exists with email "jane@example.com"
    And the user is authenticated as "jane@example.com"

  Scenario Outline: EDGE-09.1 Non-Latin and multi-byte names are accepted within the limit
    When the user submits a profile update with name "<name>"
    Then the response status is 200 OK
    And the stored name preserves the original characters exactly

    Examples:
      | name              | note                       |
      | 李明              | CJK characters             |
      | José Müller       | Latin diacritics           |
      | Σωκράτης          | Greek script               |
      | محمد علي          | Arabic (RTL) script        |

  Scenario: EDGE-09.2 Length limit counts user-perceived characters consistently
    When the user submits a name made of emoji / surrogate-pair characters at the boundary of 100
    Then the length is measured by a clearly defined rule (code points or grapheme clusters)
    And the accept/reject decision is documented and consistent

  Scenario Outline: EDGE-09.3 Display-name derivation handles non-Western name shapes
    Given the user's name is "<name>"
    When the displayName is rendered
    Then the result matches the documented rule for "<shape>"

    Examples:
      | name        | shape                          |
      | Cher        | mononym (single token)         |
      | Jean-Pierre | hyphenated single token        |
      | 王 小明     | family-name-first convention   |

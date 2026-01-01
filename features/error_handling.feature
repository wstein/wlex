Feature: Lexer error handling
  Validate how the lexer deals with illegal input characters and error handlers.

  Scenario: error handler re-emits the illegal token
    Given a lexer that keeps illegal characters via the error handler
    When I lex "a(b)a"
    Then the tokens should match snapshot "error_handler_tokens"

  Scenario: missing error handler raises an exception
    Given a lexer without an error handler
    When I lex "a(b)a"
    Then an illegal character error is raised

  Scenario: error handler can swallow characters
    Given a lexer whose error handler drops the illegal token
    When I lex "a1"
    Then the tokens should match snapshot "error_handler_nil_tokens"

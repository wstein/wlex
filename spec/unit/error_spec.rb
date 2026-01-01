# frozen_string_literal: true

RSpec.describe WLex::Lexer, '#error' do
  it 'registers error handler' do
    stub_const('MyLexer', Class.new(described_class) do
      tokens(:IDENTIFIER)

      rule(:IDENTIFIER, /a|b/)

      error do |_lexer, token|
        token
      end

      ignore " \t"
    end)
    my_lexer = MyLexer.new
    expect(my_lexer.lex('a(b)a').map(&:to_ary)).to eq([
                                                        [:IDENTIFIER, 'a', 1, 1],
                                                        [:error, '(', 1, 2],
                                                        [:IDENTIFIER, 'b', 1, 3],
                                                        [:error, ')', 1, 4],
                                                        [:IDENTIFIER, 'a', 1, 5]
                                                      ])
  end

  it 'raises error without error handler' do
    stub_const('MyLexer', Class.new(described_class) do
      tokens(:IDENTIFIER)

      rule(:IDENTIFIER, /a|b/)

      ignore " \t"
    end)
    my_lexer = MyLexer.new
    expect do
      my_lexer.lex('a(b)a').to_a
    end.to raise_error(WLex::LexerError, /Illegal character `\(`/)
  end

  it 'skips characters when the error handler returns nil' do
    stub_const('NilErrorLexer', Class.new(described_class) do
      tokens(:NUMBER)

      rule(:NUMBER, /[0-9]+/)

      error do |_lexer, _token|
        nil
      end
    end)

    lexer = NilErrorLexer.new
    expect(lexer.lex('a1').map(&:to_ary)).to eq([[:NUMBER, '1', 1, 2]])
  end
end

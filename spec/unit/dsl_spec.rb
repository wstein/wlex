# frozen_string_literal: true

RSpec.describe WLex::Lexer, 'DSL method_missing' do
  it 'delegates missing class methods to RuleDSL' do
    klass = Class.new(described_class)

    expect(klass.dsl.lex_tokens).to eq([])

    # Call a method that is implemented on RuleDSL but not on the class
    klass.tokens(:FOO, :BAR)

    expect(klass.dsl.lex_tokens).to eq(%i[FOO BAR])
  end

  it 'raises NoMethodError when the method is not present on the class or DSL' do
    klass = Class.new(described_class)

    expect { klass.this_method_does_not_exist }.to raise_error(NoMethodError)
  end

  it 'reports DSL methods via respond_to?' do
    klass = Class.new(described_class)

    expect(klass.respond_to?(:tokens)).to be(true)
    expect(klass.respond_to?(:this_method_does_not_exist)).to be(false)
  end
end

# frozen_string_literal: true

RSpec.describe WLex::State, '#==' do
  it 'returns true for states with same name and lexemes' do
    lexeme_a = instance_double('Lexeme', name: :A)
    lexeme_b = instance_double('Lexeme', name: :B)

    state1 = described_class.new(:s, [lexeme_a, lexeme_b])
    state2 = described_class.new(:s, [lexeme_a, lexeme_b])

    expect(state1).to eq(state2)
  end

  it 'returns false for states with different names' do
    lexeme = instance_double('Lexeme', name: :A)

    state1 = described_class.new(:s1, [lexeme])
    state2 = described_class.new(:s2, [lexeme])

    expect(state1).not_to eq(state2)
  end

  it 'returns false for states with different lexemes' do
    lexeme_a = instance_double('Lexeme', name: :A)
    lexeme_b = instance_double('Lexeme', name: :B)

    state1 = described_class.new(:s, [lexeme_a])
    state2 = described_class.new(:s, [lexeme_b])

    expect(state1).not_to eq(state2)
  end
end

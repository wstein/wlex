# frozen_string_literal: true

RSpec.describe WLex::Lexeme, '#==' do
  it 'is equal when names match' do
    l1 = described_class.new(:A, /a/)
    l2 = described_class.new(:A, /b/)

    expect(l1).to eq(l2)
  end

  it 'is not equal when names differ' do
    l1 = described_class.new(:A, /a/)
    l2 = described_class.new(:B, /a/)

    expect(l1).not_to eq(l2)
  end
end

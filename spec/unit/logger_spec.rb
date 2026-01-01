# frozen_string_literal: true

RSpec.describe WLex::Logger do
  it 'forwards info to the underlying logger' do
    logger = described_class.new
    inner = double('inner')
    expect(inner).to receive(:info).with('test info')
    logger.instance_variable_set(:@logger, inner)

    logger.info('test info')
  end

  it 'forwards error to the underlying logger' do
    logger = described_class.new
    inner = double('inner')
    expect(inner).to receive(:error).with('test error')
    logger.instance_variable_set(:@logger, inner)

    logger.error('test error')
  end
end

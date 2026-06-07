require "test_helper"

class NoopTest < Minitest::Test
  def test_to_markdown_returns_empty_string
    %w[table_of_contents transcription unsupported].each do |type|
      assert_equal "", NotionToObsidian::Blocks::Noop.new({ "type" => type }).to_markdown
    end
  end
end

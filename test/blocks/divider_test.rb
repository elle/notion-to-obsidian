require "test_helper"

class DividerTest < Minitest::Test
  def test_to_markdown_renders_horizontal_rule
    assert_equal "---", NotionToObsidian::Blocks::Divider.new({ "type" => "divider" }).to_markdown
  end
end

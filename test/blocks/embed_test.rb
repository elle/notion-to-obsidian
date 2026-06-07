require "test_helper"

class EmbedTest < Minitest::Test
  def test_to_markdown_renders_url_only_when_caption_empty
    block = { "type" => "embed", "embed" => { "url" => "https://example.com", "caption" => [] } }
    assert_equal "[https://example.com](https://example.com)", NotionToObsidian::Blocks::Embed.new(block).to_markdown
  end

  def test_to_markdown_returns_empty_for_blank_url
    block = { "type" => "embed", "embed" => { "url" => "", "caption" => [] } }
    assert_equal "", NotionToObsidian::Blocks::Embed.new(block).to_markdown
  end
end

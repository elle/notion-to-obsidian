require "test_helper"

class LinkPreviewTest < Minitest::Test
  def test_to_markdown_renders_url_as_markdown_link
    block = { "type" => "link_preview", "link_preview" => { "url" => "https://example.com" } }
    assert_equal "[https://example.com](https://example.com)", NotionToObsidian::Blocks::LinkPreview.new(block).to_markdown
  end

  def test_to_markdown_returns_empty_for_blank_url
    block = { "type" => "link_preview", "link_preview" => { "url" => "" } }
    assert_equal "", NotionToObsidian::Blocks::LinkPreview.new(block).to_markdown
  end
end

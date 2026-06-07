require "test_helper"

class BookmarkTest < Minitest::Test
  def test_to_markdown_renders_url_only_when_caption_empty
    block = { "type" => "bookmark", "bookmark" => { "url" => "https://example.com", "caption" => [] } }
    assert_equal "[https://example.com](https://example.com)", NotionToObsidian::Blocks::Bookmark.new(block).to_markdown
  end

  def test_to_markdown_renders_with_caption_text
    block = {
      "type" => "bookmark",
      "bookmark" => {
        "url" => "https://example.com",
        "caption" => [{
          "type" => "text",
          "text" => { "content" => "Example", "link" => nil },
          "annotations" => default_annotations,
          "plain_text" => "Example",
          "href" => nil
        }]
      }
    }
    assert_equal "[Example](https://example.com)", NotionToObsidian::Blocks::Bookmark.new(block).to_markdown
  end

  def test_to_markdown_returns_empty_for_blank_url
    block = { "type" => "bookmark", "bookmark" => { "url" => "", "caption" => [] } }
    assert_equal "", NotionToObsidian::Blocks::Bookmark.new(block).to_markdown
  end

  private

  def default_annotations
    {
      "bold" => false, "italic" => false, "strikethrough" => false,
      "underline" => false, "code" => false, "color" => "default"
    }
  end
end

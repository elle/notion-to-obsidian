require "test_helper"

class ParagraphTest < Minitest::Test
  def test_to_markdown_renders_empty_paragraph_as_empty_string
    block = paragraph_block([])
    assert_equal "", NotionToObsidian::Blocks::Paragraph.new(block).to_markdown
  end

  def test_to_markdown_renders_inline_formatting
    block = paragraph_block([text_segment("hi", bold: true)])
    assert_equal "**hi**", NotionToObsidian::Blocks::Paragraph.new(block).to_markdown
  end

  def test_to_markdown_renders_plain_text
    block = paragraph_block([text_segment("hello")])
    assert_equal "hello", NotionToObsidian::Blocks::Paragraph.new(block).to_markdown
  end

  private

  def paragraph_block(segments)
    { "type" => "paragraph", "paragraph" => { "rich_text" => segments } }
  end

  def text_segment(text, bold: false)
    {
      "type" => "text",
      "text" => { "content" => text, "link" => nil },
      "annotations" => {
        "bold" => bold, "italic" => false, "strikethrough" => false,
        "underline" => false, "code" => false, "color" => "default"
      },
      "plain_text" => text,
      "href" => nil
    }
  end
end

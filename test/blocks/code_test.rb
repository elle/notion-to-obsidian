require "test_helper"

class CodeTest < Minitest::Test
  def test_to_markdown_does_not_apply_rich_text_formatting_inside_code
    block = code_block("**bold** stays literal", language: "ruby", bold: true)
    expected = "```ruby\n**bold** stays literal\n```"
    assert_equal expected, NotionToObsidian::Blocks::Code.new(block).to_markdown
  end

  def test_to_markdown_handles_empty_language
    block = code_block("plain", language: nil)
    assert_equal "```\nplain\n```", NotionToObsidian::Blocks::Code.new(block).to_markdown
  end

  def test_to_markdown_preserves_multiline_content
    block = code_block("def foo\n  :bar\nend", language: "ruby")
    expected = "```ruby\ndef foo\n  :bar\nend\n```"
    assert_equal expected, NotionToObsidian::Blocks::Code.new(block).to_markdown
  end

  def test_to_markdown_renders_fenced_code_block_with_language
    block = code_block("puts :hello", language: "ruby")
    expected = "```ruby\nputs :hello\n```"
    assert_equal expected, NotionToObsidian::Blocks::Code.new(block).to_markdown
  end

  private

  def code_block(content, language:, bold: false)
    {
      "type" => "code",
      "code" => {
        "language" => language,
        "rich_text" => [{
          "type" => "text",
          "text" => { "content" => content, "link" => nil },
          "annotations" => {
            "bold" => bold, "italic" => false, "strikethrough" => false,
            "underline" => false, "code" => false, "color" => "default"
          },
          "plain_text" => content,
          "href" => nil
        }]
      }
    }
  end
end

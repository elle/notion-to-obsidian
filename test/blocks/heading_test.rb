require "test_helper"

class HeadingTest < Minitest::Test
  def test_to_markdown_renders_heading_1
    assert_equal "# Title", NotionToObsidian::Blocks::Heading.new(heading_block(1, "Title")).to_markdown
  end

  def test_to_markdown_renders_heading_2
    assert_equal "## Title", NotionToObsidian::Blocks::Heading.new(heading_block(2, "Title")).to_markdown
  end

  def test_to_markdown_renders_heading_3
    assert_equal "### Title", NotionToObsidian::Blocks::Heading.new(heading_block(3, "Title")).to_markdown
  end

  def test_to_markdown_renders_heading_4
    assert_equal "#### Title", NotionToObsidian::Blocks::Heading.new(heading_block(4, "Title")).to_markdown
  end

  def test_to_markdown_renders_inline_formatting_in_heading
    block = heading_block(2, "x", bold: true)
    assert_equal "## **x**", NotionToObsidian::Blocks::Heading.new(block).to_markdown
  end

  def test_to_markdown_renders_toggleable_heading_with_children_inlined
    block = heading_block(1, "Section", toggleable: true)
    block["children"] = [{ "type" => "paragraph" }]
    renderer = ->(_children, depth:) { "body content" }
    assert_equal "# Section\n\nbody content", NotionToObsidian::Blocks::Heading.new(block, child_renderer: renderer).to_markdown
  end

  def test_to_markdown_renders_toggleable_heading_without_children_as_plain_heading
    block = heading_block(1, "Empty", toggleable: true)
    assert_equal "# Empty", NotionToObsidian::Blocks::Heading.new(block).to_markdown
  end

  def test_to_markdown_ignores_children_on_non_toggleable_heading
    block = heading_block(1, "Heading")
    block["children"] = [{ "type" => "paragraph" }]
    renderer = ->(_children, depth:) { "body" }
    assert_equal "# Heading", NotionToObsidian::Blocks::Heading.new(block, child_renderer: renderer).to_markdown
  end

  private

  def heading_block(level, text, bold: false, toggleable: false)
    key = "heading_#{level}"
    {
      "type" => key,
      key => {
        "rich_text" => [{
          "type" => "text",
          "text" => { "content" => text, "link" => nil },
          "annotations" => {
            "bold" => bold, "italic" => false, "strikethrough" => false,
            "underline" => false, "code" => false, "color" => "default"
          },
          "plain_text" => text,
          "href" => nil
        }],
        "is_toggleable" => toggleable
      }
    }
  end
end

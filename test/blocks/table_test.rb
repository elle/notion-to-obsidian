require "test_helper"

class TableTest < Minitest::Test
  def test_to_markdown_collapses_newlines_in_cells
    block = table_block(has_header: false, rows: [["line1\nline2", "ok"]])
    expected = "|  |  |\n| --- | --- |\n| line1 line2 | ok |"
    assert_equal expected, NotionToObsidian::Blocks::Table.new(block).to_markdown
  end

  def test_to_markdown_emits_empty_string_when_no_rows
    block = table_block(has_header: true, rows: [])
    assert_equal "", NotionToObsidian::Blocks::Table.new(block).to_markdown
  end

  def test_to_markdown_emits_empty_header_when_has_column_header_is_false
    block = table_block(has_header: false, rows: [["a", "b"], ["c", "d"]])
    expected = "|  |  |\n| --- | --- |\n| a | b |\n| c | d |"
    assert_equal expected, NotionToObsidian::Blocks::Table.new(block).to_markdown
  end

  def test_to_markdown_escapes_pipes_in_cells
    block = table_block(has_header: false, rows: [["a|b", "c"]])
    assert_includes NotionToObsidian::Blocks::Table.new(block).to_markdown, "| a\\|b | c |"
  end

  def test_to_markdown_preserves_inline_formatting_in_cells
    block = table_block(has_header: true, rows: [
      [segment("Col 1"), segment("Col 2")],
      [segment("bold cell", bold: true), segment("plain")]
    ])
    expected = "| Col 1 | Col 2 |\n| --- | --- |\n| **bold cell** | plain |"
    assert_equal expected, NotionToObsidian::Blocks::Table.new(block).to_markdown
  end

  def test_to_markdown_renders_first_row_as_header_when_has_column_header_is_true
    block = table_block(has_header: true, rows: [["What does the board do?", "What does management do?"], ["a", "b"]])
    expected = "| What does the board do? | What does management do? |\n| --- | --- |\n| a | b |"
    assert_equal expected, NotionToObsidian::Blocks::Table.new(block).to_markdown
  end

  private

  def segment(text, bold: false)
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

  def table_block(has_header:, rows:)
    row_blocks = rows.map do |row|
      {
        "type" => "table_row",
        "table_row" => {
          "cells" => row.map { |entry| entry.is_a?(Hash) ? [entry] : [segment(entry)] }
        }
      }
    end
    {
      "type" => "table",
      "table" => {
        "table_width" => rows.first&.size || 0,
        "has_column_header" => has_header,
        "has_row_header" => false
      },
      "children" => row_blocks
    }
  end
end

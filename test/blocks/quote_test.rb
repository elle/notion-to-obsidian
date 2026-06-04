require "test_helper"

class QuoteTest < Minitest::Test
  def test_to_markdown_prefixes_children_with_blockquote
    block = quote_block("Main quote", children: [{ "type" => "paragraph" }])
    renderer = ->(_blocks, depth:) { "extra line\nand another" }
    quote = NotionToObsidian::Blocks::Quote.new(block, child_renderer: renderer)
    expected = "> Main quote\n> extra line\n> and another"
    assert_equal expected, quote.to_markdown
  end

  def test_to_markdown_renders_blockquote_for_rich_text
    block = quote_block("To be or not to be")
    assert_equal "> To be or not to be", NotionToObsidian::Blocks::Quote.new(block).to_markdown
  end

  private

  def quote_block(text, children: [])
    {
      "type" => "quote",
      "quote" => { "rich_text" => [segment(text)] },
      "children" => children
    }
  end

  def segment(text)
    {
      "type" => "text",
      "text" => { "content" => text, "link" => nil },
      "annotations" => {
        "bold" => false, "italic" => false, "strikethrough" => false,
        "underline" => false, "code" => false, "color" => "default"
      },
      "plain_text" => text,
      "href" => nil
    }
  end
end

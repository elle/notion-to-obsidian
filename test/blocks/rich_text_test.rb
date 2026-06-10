require "test_helper"

class RichTextTest < Minitest::Test
  def test_to_markdown_handles_empty_segments
    rt = NotionToObsidian::Blocks::RichText.new([])
    assert_equal "", rt.to_markdown
  end

  def test_to_markdown_handles_nil
    rt = NotionToObsidian::Blocks::RichText.new(nil)
    assert_equal "", rt.to_markdown
  end

  def test_to_markdown_renders_bold
    rt = NotionToObsidian::Blocks::RichText.new([segment("hello", bold: true)])
    assert_equal "**hello**", rt.to_markdown
  end

  def test_to_markdown_renders_bold_italic_combined
    rt = NotionToObsidian::Blocks::RichText.new([segment("hello", bold: true, italic: true)])
    assert_equal "***hello***", rt.to_markdown
  end

  def test_to_markdown_renders_code_inside_link
    rt = NotionToObsidian::Blocks::RichText.new([segment("api", code: true, link: "https://example.com")])
    assert_equal "[`api`](https://example.com)", rt.to_markdown
  end

  def test_to_markdown_renders_inline_code
    rt = NotionToObsidian::Blocks::RichText.new([segment("x = 1", code: true)])
    assert_equal "`x = 1`", rt.to_markdown
  end

  def test_to_markdown_renders_italic
    rt = NotionToObsidian::Blocks::RichText.new([segment("hello", italic: true)])
    assert_equal "*hello*", rt.to_markdown
  end

  def test_to_markdown_renders_link
    rt = NotionToObsidian::Blocks::RichText.new([segment("click", link: "https://example.com")])
    assert_equal "[click](https://example.com)", rt.to_markdown
  end

  def test_to_markdown_renders_plain_text
    rt = NotionToObsidian::Blocks::RichText.new([segment("hello")])
    assert_equal "hello", rt.to_markdown
  end

  def test_to_markdown_renders_strikethrough
    rt = NotionToObsidian::Blocks::RichText.new([segment("old", strikethrough: true)])
    assert_equal "~~old~~", rt.to_markdown
  end

  def test_to_markdown_renders_underline_as_html
    rt = NotionToObsidian::Blocks::RichText.new([segment("warn", underline: true)])
    assert_equal "<u>warn</u>", rt.to_markdown
  end

  def test_to_markdown_joins_multiple_segments
    rt = NotionToObsidian::Blocks::RichText.new([
      segment("My name is "),
      segment("Isabel Nyo", link: "http://eisabainyo.net/weblog/about")
    ])
    assert_equal "My name is [Isabel Nyo](http://eisabainyo.net/weblog/about)", rt.to_markdown
  end

  def test_to_markdown_renders_equation
    rt = NotionToObsidian::Blocks::RichText.new([
      { "type" => "equation", "equation" => { "expression" => "E = mc^2" }, "plain_text" => "E = mc^2" }
    ])
    assert_equal "$E = mc^2$", rt.to_markdown
  end

  def test_to_markdown_renders_page_mention_as_wikilink_when_path_map_resolves
    path_map = stub_path_map("page-42" => "Notes/Important")
    rt = NotionToObsidian::Blocks::RichText.new([page_mention("Important", id: "page-42")], path_map: path_map)
    assert_equal "[[Notes/Important]]", rt.to_markdown
  end

  def test_to_markdown_falls_back_to_plain_text_for_page_mention_when_path_map_misses
    path_map = stub_path_map({})
    rt = NotionToObsidian::Blocks::RichText.new([page_mention("Important", id: "page-42")], path_map: path_map)
    assert_equal "Important", rt.to_markdown
  end

  def test_to_markdown_falls_back_to_plain_text_for_page_mention_without_path_map
    rt = NotionToObsidian::Blocks::RichText.new([page_mention("Important", id: "page-42")])
    assert_equal "Important", rt.to_markdown
  end

  def test_to_plain_text_strips_all_formatting_and_links
    rt = NotionToObsidian::Blocks::RichText.new([
      segment("Click "),
      segment("here", link: "https://example.com"),
      segment(" now", bold: true)
    ])
    assert_equal "Click here now", rt.to_plain_text
  end

  private

  def page_mention(title, id:)
    {
      "type" => "mention",
      "mention" => { "type" => "page", "page" => { "id" => id } },
      "annotations" => default_annotations,
      "plain_text" => title,
      "href" => nil
    }
  end

  def segment(text, bold: false, italic: false, strikethrough: false, underline: false, code: false, link: nil)
    {
      "type" => "text",
      "text" => { "content" => text, "link" => link.nil? ? nil : { "url" => link } },
      "annotations" => default_annotations.merge(
        "bold" => bold,
        "italic" => italic,
        "strikethrough" => strikethrough,
        "underline" => underline,
        "code" => code
      ),
      "plain_text" => text,
      "href" => link
    }
  end

  def default_annotations
    {
      "bold" => false,
      "italic" => false,
      "strikethrough" => false,
      "underline" => false,
      "code" => false,
      "color" => "default"
    }
  end

  def stub_path_map(map)
    path_map = Object.new
    path_map.define_singleton_method(:lookup) { |id| map[id] }
    path_map
  end
end

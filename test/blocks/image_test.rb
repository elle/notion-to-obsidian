require "test_helper"

class ImageTest < Minitest::Test
  def test_to_markdown_renders_caption_as_alt_text
    block = image_block(source_type: "external", url: "https://example.com/x.png", caption: "A cat")
    assert_equal "![A cat](https://example.com/x.png)", NotionToObsidian::Blocks::Image.new(block).to_markdown
  end

  def test_to_markdown_strips_markdown_from_caption_to_prevent_nested_brackets
    block = image_block(
      source_type: "external",
      url: "https://example.com/x.png",
      caption_segments: [
        text_segment("Visit "),
        text_segment("our site", link: "https://gum.co/ctotoolkit")
      ]
    )
    assert_equal "![Visit our site](https://example.com/x.png)", NotionToObsidian::Blocks::Image.new(block).to_markdown
  end

  def test_to_markdown_returns_empty_for_blank_url
    block = image_block(source_type: "external", url: "")
    assert_equal "", NotionToObsidian::Blocks::Image.new(block).to_markdown
  end

  def test_to_markdown_uses_external_url_directly
    block = image_block(source_type: "external", url: "https://example.com/img.png")
    assert_equal "![](https://example.com/img.png)", NotionToObsidian::Blocks::Image.new(block).to_markdown
  end

  def test_to_markdown_uses_resolved_local_path_for_notion_hosted_file
    block = image_block(source_type: "file", url: "https://s3.aws.com/img.png?sig=x", id: "b1")
    resolver = stub_resolver("b1" => "_assets/b1.png")
    assert_equal "![](_assets/b1.png)", NotionToObsidian::Blocks::Image.new(block, asset_resolver: resolver).to_markdown
  end

  def test_to_markdown_falls_back_to_url_when_resolver_returns_nil
    block = image_block(source_type: "file", url: "https://s3.aws.com/img.png?sig=x", id: "b1")
    resolver = stub_resolver({})
    assert_equal "![](https://s3.aws.com/img.png?sig=x)", NotionToObsidian::Blocks::Image.new(block, asset_resolver: resolver).to_markdown
  end

  private

  def image_block(source_type:, url:, caption: nil, caption_segments: nil, id: "img-block")
    segments = caption_segments || caption_from(caption)
    payload = { "type" => source_type, "caption" => segments }
    case source_type
    when "file" then payload["file"] = { "url" => url }
    when "external" then payload["external"] = { "url" => url }
    end
    { "id" => id, "type" => "image", "image" => payload }
  end

  def caption_from(caption)
    return [] if caption.nil? || caption.empty?
    [text_segment(caption)]
  end

  def text_segment(content, link: nil)
    {
      "type" => "text",
      "text" => { "content" => content, "link" => link.nil? ? nil : { "url" => link } },
      "annotations" => {
        "bold" => false, "italic" => false, "strikethrough" => false,
        "underline" => false, "code" => false, "color" => "default"
      },
      "plain_text" => content,
      "href" => link
    }
  end

  def stub_resolver(map)
    resolver = Object.new
    resolver.define_singleton_method(:resolve) { |block_id:, url:| map[block_id] }
    resolver
  end
end

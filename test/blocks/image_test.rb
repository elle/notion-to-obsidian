require "test_helper"

class ImageTest < Minitest::Test
  def test_to_markdown_renders_caption_as_alt_text
    block = image_block(source_type: "external", url: "https://example.com/x.png", caption: "A cat")
    assert_equal "![A cat](https://example.com/x.png)", NotionToObsidian::Blocks::Image.new(block).to_markdown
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

  def image_block(source_type:, url:, caption: nil, id: "img-block")
    payload = { "type" => source_type, "caption" => caption_segments(caption) }
    case source_type
    when "file" then payload["file"] = { "url" => url }
    when "external" then payload["external"] = { "url" => url }
    end
    { "id" => id, "type" => "image", "image" => payload }
  end

  def caption_segments(caption)
    return [] if caption.nil? || caption.empty?
    [{
      "type" => "text",
      "text" => { "content" => caption, "link" => nil },
      "annotations" => {
        "bold" => false, "italic" => false, "strikethrough" => false,
        "underline" => false, "code" => false, "color" => "default"
      },
      "plain_text" => caption,
      "href" => nil
    }]
  end

  def stub_resolver(map)
    resolver = Object.new
    resolver.define_singleton_method(:resolve) { |block_id:, url:| map[block_id] }
    resolver
  end
end

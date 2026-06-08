require "test_helper"

class BlocksFileTest < Minitest::Test
  def test_to_markdown_falls_back_to_File_when_no_name_or_caption
    block = file_block(source_type: "external", url: "https://example.com/x.pdf")
    assert_equal "[File](https://example.com/x.pdf)", NotionToObsidian::Blocks::File.new(block).to_markdown
  end

  def test_to_markdown_links_with_name_field_when_present
    block = file_block(source_type: "file", url: "https://s3.aws/file.epub?sig=x", id: "b1", name: "Wardley Maps.epub")
    resolver = stub_resolver("b1" => "_assets/b1.epub")
    assert_equal "[Wardley Maps.epub](_assets/b1.epub)", NotionToObsidian::Blocks::File.new(block, asset_resolver: resolver).to_markdown
  end

  def test_to_markdown_prefers_caption_over_name
    block = file_block(source_type: "external", url: "https://example.com/x.pdf", name: "fallback.pdf", caption: "Quarterly report")
    assert_equal "[Quarterly report](https://example.com/x.pdf)", NotionToObsidian::Blocks::File.new(block).to_markdown
  end

  private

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

  def file_block(source_type:, url:, caption: nil, name: nil, id: "file-block")
    payload = { "type" => source_type, "caption" => caption_segments(caption) }
    payload["name"] = name if name
    case source_type
    when "file" then payload["file"] = { "url" => url }
    when "external" then payload["external"] = { "url" => url }
    end
    { "id" => id, "type" => "file", "file" => payload }
  end

  def stub_resolver(map)
    resolver = Object.new
    resolver.define_singleton_method(:resolve) { |block_id:, url:| map[block_id] }
    resolver
  end
end

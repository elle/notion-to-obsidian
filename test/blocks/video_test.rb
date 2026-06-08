require "test_helper"

class VideoTest < Minitest::Test
  def test_to_markdown_defaults_to_Video_label_for_youtube_link
    block = video_block(source_type: "external", url: "https://youtube.com/watch?v=x")
    assert_equal "[Video](https://youtube.com/watch?v=x)", NotionToObsidian::Blocks::Video.new(block).to_markdown
  end

  def test_to_markdown_uses_caption_when_present
    block = video_block(source_type: "external", url: "https://youtube.com/watch?v=x", caption: "Talk by Jane")
    assert_equal "[Talk by Jane](https://youtube.com/watch?v=x)", NotionToObsidian::Blocks::Video.new(block).to_markdown
  end

  private

  def video_block(source_type:, url:, caption: nil)
    payload = { "type" => source_type, "caption" => caption_segments(caption) }
    case source_type
    when "external" then payload["external"] = { "url" => url }
    when "file" then payload["file"] = { "url" => url }
    end
    { "id" => "vid", "type" => "video", "video" => payload }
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
end

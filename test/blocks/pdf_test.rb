require "test_helper"

class PdfTest < Minitest::Test
  def test_to_markdown_defaults_to_PDF_label
    block = pdf_block(source_type: "external", url: "https://example.com/doc.pdf")
    assert_equal "[PDF](https://example.com/doc.pdf)", NotionToObsidian::Blocks::Pdf.new(block).to_markdown
  end

  def test_to_markdown_uses_caption_when_present
    block = pdf_block(source_type: "external", url: "https://example.com/doc.pdf", caption: "Intro to X")
    assert_equal "[Intro to X](https://example.com/doc.pdf)", NotionToObsidian::Blocks::Pdf.new(block).to_markdown
  end

  private

  def pdf_block(source_type:, url:, caption: nil)
    payload = { "type" => source_type, "caption" => caption_segments(caption) }
    case source_type
    when "external" then payload["external"] = { "url" => url }
    when "file" then payload["file"] = { "url" => url }
    end
    { "id" => "pdf", "type" => "pdf", "pdf" => payload }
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

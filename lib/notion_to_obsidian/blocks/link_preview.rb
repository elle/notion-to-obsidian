module NotionToObsidian
  module Blocks
    class LinkPreview < Base
      def to_markdown
        url = @block.dig("link_preview", "url").to_s
        return "" if url.empty?
        "[#{url}](#{url})"
      end
    end
  end
end

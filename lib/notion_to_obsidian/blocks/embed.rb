module NotionToObsidian
  module Blocks
    class Embed < Base
      def to_markdown
        url = @block.dig("embed", "url").to_s
        return "" if url.empty?
        text = caption.empty? ? url : caption
        "[#{text}](#{url})"
      end

      private

      def caption
        RichText.new(@block.dig("embed", "caption"), path_map: @path_map).to_markdown
      end
    end
  end
end

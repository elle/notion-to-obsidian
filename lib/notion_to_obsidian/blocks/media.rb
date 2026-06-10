module NotionToObsidian
  module Blocks
    class Media < Base
      def to_markdown
        return "" if url.empty?
        format_link(target_for_link)
      end

      private

      def block_data
        @block[type] || {}
      end

      def caption_text
        RichText.new(block_data["caption"], path_map: @path_map).to_plain_text
      end

      def default_display_text
        type.capitalize
      end

      def display_text
        caption = caption_text
        return caption unless caption.empty?
        default_display_text
      end

      def format_link(target)
        "[#{display_text}](#{target})"
      end

      def notion_hosted?
        block_data["type"] == "file"
      end

      def target_for_link
        return url unless notion_hosted? && @asset_resolver
        local = @asset_resolver.resolve(block_id: @block["id"], url: url)
        local || url
      end

      def url
        case block_data["type"]
        when "file"
          block_data.dig("file", "url").to_s
        when "external"
          block_data.dig("external", "url").to_s
        else
          ""
        end
      end
    end
  end
end

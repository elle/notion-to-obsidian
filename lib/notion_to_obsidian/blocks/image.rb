module NotionToObsidian
  module Blocks
    class Image < Media
      private

      def default_display_text
        ""
      end

      def format_link(target)
        "![#{display_text}](#{target})"
      end
    end
  end
end

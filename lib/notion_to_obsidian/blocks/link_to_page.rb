module NotionToObsidian
  module Blocks
    class LinkToPage < Base
      def to_markdown
        target = @path_map&.lookup(target_id)
        return "[[#{target}]]" if target
        ""
      end

      private

      def target_id
        @block.dig("link_to_page", "page_id") || @block.dig("link_to_page", "database_id")
      end
    end
  end
end

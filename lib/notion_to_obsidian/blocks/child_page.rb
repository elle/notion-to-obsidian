module NotionToObsidian
  module Blocks
    class ChildPage < Base
      def to_markdown
        target = @path_map&.lookup(@block["id"])
        return "[[#{target}]]" if target
        @block.dig("child_page", "title").to_s
      end
    end
  end
end

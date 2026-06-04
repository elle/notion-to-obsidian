module NotionToObsidian
  module Blocks
    class ChildDatabase < Base
      def to_markdown
        target = @path_map&.lookup(@block["id"])
        return "[[#{target}]]" if target
        @block.dig("child_database", "title").to_s
      end
    end
  end
end

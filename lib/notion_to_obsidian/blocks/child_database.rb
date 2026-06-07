module NotionToObsidian
  module Blocks
    class ChildDatabase < Base
      UNNAMED_TITLES = ["", "Untitled"].freeze

      def to_markdown
        target = @path_map&.lookup(@block["id"])
        return "[[#{target}]]" if target
        title = @block.dig("child_database", "title").to_s.strip
        return "" if UNNAMED_TITLES.include?(title)
        title
      end
    end
  end
end

module NotionToObsidian
  module Blocks
    class Heading < Base
      def to_markdown
        line = "#{"#" * level} #{rich_text}"
        return line unless toggleable?
        body = children_markdown
        return line if body.empty?
        "#{line}\n\n#{body}"
      end

      private

      def children_markdown
        children = @block["children"] || []
        return "" if children.empty? || @child_renderer.nil?
        @child_renderer.call(children, depth: 0)
      end

      def level
        type.sub("heading_", "").to_i
      end

      def toggleable?
        @block.dig(type, "is_toggleable") == true
      end
    end
  end
end

module NotionToObsidian
  module Blocks
    class Container < Base
      private

      def children_markdown
        children = @block["children"] || []
        return "" if children.empty? || @child_renderer.nil?
        @child_renderer.call(children, depth: 0)
      end

      def prefix_lines(content, prefix)
        content.split("\n").map { |line| line.empty? ? prefix.rstrip : "#{prefix}#{line}" }.join("\n")
      end
    end
  end
end

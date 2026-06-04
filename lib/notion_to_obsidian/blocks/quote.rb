module NotionToObsidian
  module Blocks
    class Quote < Container
      def to_markdown
        body = [rich_text, children_markdown].reject(&:empty?).join("\n")
        prefix_lines(body, "> ")
      end
    end
  end
end

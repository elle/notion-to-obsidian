module NotionToObsidian
  module Blocks
    class Toggle < Container
      def to_markdown
        body = children_markdown
        return title_line if body.empty?
        "#{title_line}\n#{prefix_lines(body, "> ")}"
      end

      private

      def title_line
        title = rich_text
        return "> [!note]-" if title.empty?
        "> [!note]- #{title}"
      end
    end
  end
end

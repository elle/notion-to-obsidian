module NotionToObsidian
  module Blocks
    class Callout < Container
      def to_markdown
        body = [rich_text, children_markdown].reject(&:empty?).join("\n")
        type_line = "> [!note]#{icon_suffix}"
        return type_line if body.empty?
        "#{type_line}\n#{prefix_lines(body, "> ")}"
      end

      private

      def icon_suffix
        icon = @block.dig("callout", "icon")
        return "" if icon.nil? || icon["type"] != "emoji"
        " #{icon["emoji"]}"
      end
    end
  end
end

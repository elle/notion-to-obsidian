module NotionToObsidian
  module Blocks
    class List
      LIST_ITEM_TYPES = %w[bulleted_list_item numbered_list_item to_do].freeze

      def self.item?(block)
        LIST_ITEM_TYPES.include?(block["type"])
      end

      def initialize(items, path_map: nil, child_renderer: nil)
        @items = items
        @path_map = path_map
        @child_renderer = child_renderer
      end

      def to_markdown(depth: 0)
        @items.map { |item| render_item(item, depth: depth) }.join("\n")
      end

      private

      def bullet_for(item)
        case item["type"]
        when "bulleted_list_item"
          "-"
        when "numbered_list_item"
          "1."
        when "to_do"
          if item.dig("to_do", "checked")
            "- [x]"
          else
            "- [ ]"
          end
        end
      end

      def render_item(item, depth:)
        indent = "  " * depth
        text = RichText.new(item.dig(item["type"], "rich_text"), path_map: @path_map).to_markdown
        line = "#{indent}#{bullet_for(item)} #{text}"

        nested = render_nested(item["children"] || [], depth: depth + 1)
        return line if nested.empty?

        "#{line}\n#{nested}"
      end

      def render_nested(children, depth:)
        sublists, others = children.partition { |c| self.class.item?(c) }
        parts = []
        parts << List.new(sublists, path_map: @path_map, child_renderer: @child_renderer).to_markdown(depth: depth) if sublists.any?
        parts << @child_renderer.call(others, depth: depth) if @child_renderer && others.any?
        parts.reject(&:empty?).join("\n")
      end
    end
  end
end

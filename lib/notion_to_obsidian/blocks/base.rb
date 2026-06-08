module NotionToObsidian
  module Blocks
    class Base
      def initialize(block, path_map: nil, child_renderer: nil, asset_resolver: nil)
        @block = block
        @path_map = path_map
        @child_renderer = child_renderer
        @asset_resolver = asset_resolver
      end

      private

      def rich_text(key = type)
        segments = @block.dig(key, "rich_text")
        RichText.new(segments, path_map: @path_map).to_markdown
      end

      def type
        @block["type"]
      end
    end
  end
end

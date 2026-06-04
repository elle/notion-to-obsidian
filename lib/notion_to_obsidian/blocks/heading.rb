module NotionToObsidian
  module Blocks
    class Heading < Base
      def to_markdown
        "#{"#" * level} #{rich_text}"
      end

      private

      def level
        type.sub("heading_", "").to_i
      end
    end
  end
end

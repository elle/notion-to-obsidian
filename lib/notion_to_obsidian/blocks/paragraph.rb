module NotionToObsidian
  module Blocks
    class Paragraph < Base
      def to_markdown
        rich_text
      end
    end
  end
end

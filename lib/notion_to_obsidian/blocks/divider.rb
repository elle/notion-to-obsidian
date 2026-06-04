module NotionToObsidian
  module Blocks
    class Divider < Base
      def to_markdown
        "---"
      end
    end
  end
end

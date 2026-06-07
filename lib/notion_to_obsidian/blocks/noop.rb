module NotionToObsidian
  module Blocks
    class Noop < Base
      def to_markdown
        ""
      end
    end
  end
end

module NotionToObsidian
  module Blocks
    class SyncedBlock < Base
      def to_markdown
        children = @block["children"] || []
        return "" if children.empty? || @child_renderer.nil?
        @child_renderer.call(children, depth: 0)
      end
    end
  end
end

module NotionToObsidian
  module Blocks
    class File < Media
      private

      def default_display_text
        name = block_data["name"].to_s
        return "File" if name.empty?
        name
      end
    end
  end
end

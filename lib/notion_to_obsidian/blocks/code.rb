module NotionToObsidian
  module Blocks
    class Code < Base
      def to_markdown
        "```#{language}\n#{content}\n```"
      end

      private

      def content
        Array(@block.dig("code", "rich_text")).map { |segment| segment["plain_text"] }.join
      end

      def language
        @block.dig("code", "language").to_s
      end
    end
  end
end

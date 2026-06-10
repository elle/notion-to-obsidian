module NotionToObsidian
  module Blocks
    class RichText
      def initialize(segments, path_map: nil)
        @segments = Array(segments)
        @path_map = path_map
      end

      def to_markdown
        @segments.map { |segment| render_segment(segment) }.join
      end

      def to_plain_text
        @segments.map { |segment| segment["plain_text"].to_s }.join
      end

      private

      def apply_outer_annotations(text, annotations)
        return text if annotations.nil? || text.empty?
        text = "~~#{text}~~" if annotations["strikethrough"]
        text = "<u>#{text}</u>" if annotations["underline"]
        text = "*#{text}*" if annotations["italic"]
        text = "**#{text}**" if annotations["bold"]
        text
      end

      def equation_markdown(segment)
        expression = segment.dig("equation", "expression").to_s
        "$#{expression}$"
      end

      def inner_markdown(segment)
        case segment["type"]
        when "mention"
          mention_markdown(segment)
        when "equation"
          equation_markdown(segment)
        else
          text_markdown(segment)
        end
      end

      def link_for(segment)
        segment.dig("text", "link", "url") || segment["href"]
      end

      def mention_markdown(segment)
        mention = segment["mention"] || {}
        case mention["type"]
        when "page"
          wikilink_or_plain(mention.dig("page", "id"), segment["plain_text"])
        when "database"
          wikilink_or_plain(mention.dig("database", "id"), segment["plain_text"])
        else
          plain = segment["plain_text"].to_s
          href = segment["href"]
          return "[#{plain}](#{href})" if href
          plain
        end
      end

      def render_segment(segment)
        inner = inner_markdown(segment)
        apply_outer_annotations(inner, segment["annotations"])
      end

      def text_markdown(segment)
        text = segment["plain_text"].to_s
        annotations = segment["annotations"] || {}
        text = "`#{text}`" if annotations["code"] && !text.empty?
        link = link_for(segment)
        return "[#{text}](#{link})" if link
        text
      end

      def wikilink_or_plain(target_id, fallback)
        target = @path_map&.lookup(target_id)
        return fallback.to_s if target.nil?
        "[[#{target}]]"
      end
    end
  end
end

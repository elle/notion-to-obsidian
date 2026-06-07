module NotionToObsidian
  module Blocks
    class Table < Base
      def to_markdown
        rows = row_blocks
        return "" if rows.empty?

        width = @block.dig("table", "table_width") || cells_of(rows.first).size
        lines = []

        if @block.dig("table", "has_column_header")
          lines << format_row(cells_of(rows.first))
          lines << separator(width)
          rows.drop(1).each { |row| lines << format_row(cells_of(row)) }
        else
          lines << format_row([""] * width)
          lines << separator(width)
          rows.each { |row| lines << format_row(cells_of(row)) }
        end

        lines.join("\n")
      end

      private

      def cells_of(row)
        Array(row.dig("table_row", "cells")).map { |cell| format_cell(cell) }
      end

      def format_cell(cell)
        markdown = RichText.new(cell, path_map: @path_map).to_markdown
        markdown.gsub("|", "\\|").gsub("\n", " ")
      end

      def format_row(cells)
        "| #{cells.join(" | ")} |"
      end

      def row_blocks
        Array(@block["children"]).select { |child| child["type"] == "table_row" }
      end

      def separator(width)
        "| #{(["---"] * width).join(" | ")} |"
      end
    end
  end
end

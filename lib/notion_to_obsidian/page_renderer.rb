module NotionToObsidian
  class PageRenderer
    CONVERTERS = {
      "paragraph" => Blocks::Paragraph,
      "heading_1" => Blocks::Heading,
      "heading_2" => Blocks::Heading,
      "heading_3" => Blocks::Heading,
      "heading_4" => Blocks::Heading,
      "divider" => Blocks::Divider,
      "code" => Blocks::Code,
      "quote" => Blocks::Quote,
      "callout" => Blocks::Callout,
      "toggle" => Blocks::Toggle,
      "link_to_page" => Blocks::LinkToPage,
      "child_page" => Blocks::ChildPage,
      "child_database" => Blocks::ChildDatabase,
      "synced_block" => Blocks::SyncedBlock,
      "table" => Blocks::Table,
      "column_list" => Blocks::ColumnList,
      "column" => Blocks::Column,
      "bookmark" => Blocks::Bookmark,
      "embed" => Blocks::Embed,
      "link_preview" => Blocks::LinkPreview,
      "table_of_contents" => Blocks::Noop,
      "transcription" => Blocks::Noop,
      "unsupported" => Blocks::Noop,
      "image" => Blocks::Image,
      "file" => Blocks::File,
      "video" => Blocks::Video,
      "pdf" => Blocks::Pdf
    }.freeze

    def initialize(path_map: nil, asset_resolver: nil)
      @path_map = path_map
      @asset_resolver = asset_resolver
    end

    def render(blocks, depth: 0)
      groups = blocks.chunk_while { |a, b| both_list_items?(a, b) }.to_a
      groups.map { |group| render_group(group, depth: depth) }.reject(&:empty?).join("\n\n")
    end

    private

    def both_list_items?(left, right)
      Blocks::List.item?(left) && Blocks::List.item?(right)
    end

    def child_renderer
      method(:render)
    end

    def render_block(block)
      klass = CONVERTERS[block["type"]]
      return "<!-- unsupported block: #{block["type"]} -->" if klass.nil?
      klass.new(block, path_map: @path_map, child_renderer: child_renderer, asset_resolver: @asset_resolver).to_markdown
    end

    def render_group(group, depth:)
      if Blocks::List.item?(group.first)
        Blocks::List.new(group, path_map: @path_map, child_renderer: child_renderer).to_markdown(depth: depth)
      else
        render_block(group.first)
      end
    end
  end
end

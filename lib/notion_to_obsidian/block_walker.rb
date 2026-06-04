module NotionToObsidian
  class BlockWalker
    PAGE_REFERENCE_TYPES = %w[child_page child_database].freeze

    def initialize(fetcher)
      @fetcher = fetcher
    end

    def walk(root_id)
      @fetcher.call(root_id).map { |block| with_children(block) }
    end

    private

    def page_reference?(block)
      PAGE_REFERENCE_TYPES.include?(block["type"])
    end

    def synced_block_source_id(block)
      return nil unless block["type"] == "synced_block"
      block.dig("synced_block", "synced_from", "block_id")
    end

    def with_children(block)
      return block if page_reference?(block)

      source_id = synced_block_source_id(block)
      return block.merge("children" => walk(source_id)) if source_id

      return block unless block["has_children"]
      block.merge("children" => walk(block["id"]))
    end
  end
end

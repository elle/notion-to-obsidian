module NotionToObsidian
  class Client
    def initialize(token: ENV.fetch("NOTION_API_TOKEN"), config: nil)
      @raw = Notion::Client.new(token: token)
      @config = config
    end

    def all_objects(&progress)
      results = []
      @raw.search(page_size: 100) do |response|
        results.concat(response["results"] || [])
        progress&.call(response)
      end
      results
    end

    def block_children(block_id)
      blocks = []
      @raw.block_children(block_id: block_id, page_size: 100) do |response|
        blocks.concat(response["results"] || [])
      end
      blocks
    end

    def page_blocks(page_id)
      BlockWalker.new(method(:block_children)).walk(page_id)
    end

    def pages_and_databases(&progress)
      all_objects(&progress).map { |obj| wrap(obj) }
    end

    private

    def wrap(obj)
      if obj["object"] == "database"
        Database.new(obj, config: @config)
      else
        Page.from_api(obj, config: @config)
      end
    end
  end
end

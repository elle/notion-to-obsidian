module NotionToObsidian
  class PathMap
    def initialize(objects)
      @by_id = objects.each_with_object({}) { |obj, hash| hash[obj.id] = obj }
      @cache = {}
    end

    def lookup(id)
      return @cache[id] if @cache.key?(id)
      @cache[id] = compute(id)
    end

    private

    def compute(id)
      obj = @by_id[id]
      return nil if obj.nil?

      parts = []
      current = obj
      visited = Set.new
      while current && !visited.include?(current.id)
        visited << current.id
        parts.unshift(current.path_segment)
        current = parent_of(current)
      end
      parts.join("/")
    end

    def parent_of(obj)
      return nil unless obj.respond_to?(:parent_id)
      parent_id = obj.parent_id
      return nil if parent_id.nil?
      @by_id[parent_id]
    end
  end
end

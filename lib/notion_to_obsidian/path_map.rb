module NotionToObsidian
  class PathMap
    def initialize(objects)
      @by_id = objects.each_with_object({}) { |obj, hash| hash[obj.id] = obj }
      @cache = {}
      @used_paths = Set.new
      populate
    end

    def lookup(id)
      @cache[id]
    end

    private

    def compute(obj)
      return @cache[obj.id] if @cache.key?(obj.id)
      @cache[obj.id] = nil
      parent = parent_of(obj)
      parent_path = parent ? compute(parent) : nil
      base = parent_path ? "#{parent_path}/#{obj.path_segment}" : obj.path_segment
      final = disambiguate(base, obj)
      @cache[obj.id] = final
      @used_paths << final
      final
    end

    def disambiguate(base, obj)
      return base unless @used_paths.include?(base)
      "#{base}-#{obj.id[0, 8]}"
    end

    def parent_of(obj)
      return nil unless obj.respond_to?(:parent_id)
      parent_id = obj.parent_id
      return nil if parent_id.nil?
      @by_id[parent_id]
    end

    def populate
      @by_id.keys.sort.each { |id| compute(@by_id[id]) }
    end
  end
end

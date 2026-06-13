module NotionToObsidian
  class PropertyExtractor
    def initialize(properties, path_map: nil)
      @properties = properties || {}
      @path_map = path_map
    end

    def to_frontmatter_hash
      @properties.each_with_object({}) do |(name, prop), hash|
        value = extract(prop)
        next if blank?(value)
        hash[name] = value
      end
    end

    private

    def blank?(value)
      return true if value.nil?
      return true if value.respond_to?(:empty?) && value.empty?
      false
    end

    def date_value(date)
      return nil if date.nil?
      start_value = date["start"]
      end_value = date["end"]
      return start_value if end_value.nil? || end_value == start_value
      "#{start_value}/#{end_value}"
    end

    def extract(prop)
      case prop["type"]
      when "title" then nil
      when "rich_text" then plain_text(prop["rich_text"])
      when "select" then prop.dig("select", "name")
      when "multi_select" then Array(prop["multi_select"]).map { |s| s["name"] }
      when "status" then prop.dig("status", "name")
      when "checkbox" then prop["checkbox"]
      when "number" then prop["number"]
      when "url" then prop["url"]
      when "email" then prop["email"]
      when "phone_number" then prop["phone_number"]
      when "date" then date_value(prop["date"])
      when "people" then people(prop["people"])
      when "relation" then relations(prop["relation"])
      when "created_time" then prop["created_time"]
      when "last_edited_time" then prop["last_edited_time"]
      when "created_by" then prop.dig("created_by", "name")
      when "last_edited_by" then prop.dig("last_edited_by", "name")
      when "files" then files(prop["files"])
      when "formula" then formula_value(prop["formula"])
      when "rollup" then rollup_value(prop["rollup"])
      when "unique_id" then unique_id_value(prop["unique_id"])
      else nil
      end
    end

    def files(arr)
      Array(arr).map do |f|
        f["name"] || f.dig("external", "url") || f.dig("file", "url")
      end.compact
    end

    def formula_value(formula)
      return nil if formula.nil?
      case formula["type"]
      when "string" then formula["string"]
      when "number" then formula["number"]
      when "boolean" then formula["boolean"]
      when "date" then date_value(formula["date"])
      end
    end

    def people(arr)
      Array(arr).map { |p| p["name"] }.compact
    end

    def plain_text(segments)
      Array(segments).map { |s| s["plain_text"].to_s }.join
    end

    def relations(arr)
      Array(arr).map do |r|
        id = r["id"]
        target = @path_map&.lookup(id)
        next "[[#{target}]]" if target
        id
      end
    end

    def rollup_value(rollup)
      return nil if rollup.nil?
      case rollup["type"]
      when "number" then rollup["number"]
      when "date" then date_value(rollup["date"])
      when "array" then nil
      end
    end

    def unique_id_value(uid)
      return nil if uid.nil?
      number = uid["number"]
      return nil if number.nil?
      prefix = uid["prefix"]
      prefix ? "#{prefix}-#{number}" : number.to_s
    end
  end
end

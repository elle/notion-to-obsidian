require "dotenv"
require "notion-ruby-client"
require "pp"

Dotenv.load(".env.local", ".env")

Notion.configure do |config|
  config.token = ENV.fetch("NOTION_API_TOKEN")
end

client = Notion::Client.new

def title_for(result)
  title_prop = result.dig("properties", "title", "title") ||
               result.dig("properties", "Name", "title") ||
               result["title"]
  Array(title_prop).map { |t| t["plain_text"] }.join
end

puts "=== Crawling all search results ==="
all_results = []
client.search(page_size: 100) do |response|
  all_results.concat(response["results"] || [])
  print "."
end
puts "\n"

pages = all_results.select { |r| r["object"] == "page" }
databases = all_results.select { |r| r["object"] == "database" }
parent_types = all_results.group_by { |r| r["parent"]&.dig("type") }.transform_values(&:count)

puts "Total objects shared with integration: #{all_results.size}"
puts "  Pages:     #{pages.size}"
puts "  Databases: #{databases.size}"
puts "Parent type distribution: #{parent_types}"

puts "\n=== All top-level pages (parent.type == workspace) ==="
top_level = pages.select { |p| p.dig("parent", "type") == "workspace" }
top_level.each do |p|
  puts "  - #{title_for(p).inspect.ljust(50)} #{p["id"]}"
end

sample = pages.find { |p| p.dig("parent", "type") == "workspace" } || pages.first
if sample
  puts "\n=== Sample page blocks: #{title_for(sample).inspect} ==="
  puts "Page ID: #{sample["id"]}"
  puts "Properties (top-level keys): #{sample["properties"].keys.inspect}"
  puts

  blocks = []
  client.block_children(block_id: sample["id"], page_size: 100) do |response|
    blocks.concat(response["results"] || [])
  end
  puts "Block count (top-level only, no recursion yet): #{blocks.size}"
  puts
  block_types = blocks.group_by { |b| b["type"] }.transform_values(&:count)
  puts "Block type distribution:"
  block_types.sort_by { |_, count| -count }.each do |type, count|
    puts "  #{type.ljust(30)} #{count}"
  end

  puts "\n=== First 3 raw blocks (pretty-printed) ==="
  blocks.first(3).each_with_index do |block, i|
    puts "\n--- Block #{i + 1} (#{block["type"]}) ---"
    pp block
  end
end

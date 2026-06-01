$LOAD_PATH.unshift File.expand_path("lib", __dir__)

require "dotenv"
require "notion_to_obsidian"

Dotenv.load(".env.local", ".env")

Notion.configure do |config|
  config.token = ENV.fetch("NOTION_API_TOKEN")
end

config = NotionToObsidian::Config.new
client = NotionToObsidian::Client.new(config: config)

puts "=== Crawling Notion ==="
objects = client.pages_and_databases { print "."; $stdout.flush }
puts "\n"

by_class = objects.group_by(&:class).transform_values(&:count)
puts "Total objects: #{objects.size}"
by_class.sort_by { |k, _| k.name }.each do |klass, count|
  puts "  #{klass.name.split("::").last.ljust(20)} #{count}"
end

puts "\n=== Top-level pages (with personal prefix where applicable) ==="
objects
  .grep(NotionToObsidian::TopLevelPage)
  .sort_by(&:folder_name)
  .each { |p| puts "  #{p.folder_name.ljust(50)} #{p.id}" }

puts "\n=== Top-level databases ==="
objects
  .grep(NotionToObsidian::Database)
  .select { |d| d.parent_type == "workspace" }
  .sort_by(&:folder_name)
  .each { |d| puts "  #{d.folder_name.ljust(50)} #{d.id}" }

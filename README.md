# notion-to-obsidian

Export a Notion workspace to a folder of Markdown files that can be opened as an
[Obsidian](https://obsidian.md) vault. It crawls every page and database you've
shared with a Notion integration, converts each block to Markdown, downloads
referenced assets, and writes the result into a directory tree that mirrors your
workspace.

## Features

- Walks the whole workspace via the Notion API (pages **and** databases).
- Converts the full range of Notion blocks — paragraphs, headings, lists,
  callouts, quotes, toggles, code, tables, columns, bookmarks/embeds, and media
  (images, files, video, PDFs).
- Downloads Notion-hosted assets and rewrites links to point at local copies.
- Emits YAML frontmatter on every note (`notion_id`, `notion_url`, and database
  row properties).
- Resolves page links and disambiguates colliding paths so the vault matches
  your Notion hierarchy.
- Optionally prefixes personal pages so they sort separately from teamspace
  content (see [Personal pages config](#personal-pages-config)).

## Requirements

- Ruby `~> 3.4` (developed against 3.4.2)
- Bundler
- A Notion internal integration token

## Setup

1. **Install dependencies**

   ```sh
   bundle install
   ```

2. **Create a Notion integration** at
   <https://www.notion.so/my-integrations>, then share the pages/databases you
   want to export with it (in Notion: `•••` → `Connect to` → your integration).
   Sharing a top-level page grants access to all of its descendants.

3. **Configure your token.** Copy the example env file and drop in your token:

   ```sh
   cp .env.example .env.local
   ```

   ```sh
   # .env.local
   NOTION_API_TOKEN=secret_your_real_token
   ```

   `.env.local` is gitignored. Everything loads it via `Dotenv`.

4. **Create `personal_pages.yml`** (optional but expected by the default
   config — see below).

## Personal pages config

The exporter reads `personal_pages.yml` to decide which top-level pages are
"personal". Personal pages and all their descendants get a `personal-` folder
prefix so they sort apart from teamspace content. This file is **gitignored**
because it lists your private page IDs.

```yaml
# personal_pages.yml
pages:
  - title: "Chats"        # title is just a comment for your reference
    id: "1362b691-602d-8079-b21d-c9d1fdcaec4a"
    personal: false
  - title: "Journal"
    id: "1982b691-602d-806c-846b-fcef328e5ad2"
    personal: true

databases:
  - title: "Reading list"
    id: "1c72b691-602d-80f3-97e2-e0d10e6cc78c"
    personal: true
```

To discover your top-level page and database IDs, run:

```sh
bundle exec ruby spike.rb
```

It prints each top-level page/database with its ID, which you can paste into
`personal_pages.yml`.

## Usage

### Export the whole workspace

```sh
bundle exec bin/export <vault_directory>
```

This builds an inventory of your workspace, then writes every page and database
as Markdown under `<vault_directory>/`, downloading assets as it goes. Progress,
an ETA, and any page/asset errors are printed to stderr. Open
`<vault_directory>` in Obsidian when it finishes.

### Render a single page (debugging)

Print the converted Markdown for one page to stdout, without writing files:

```sh
bundle exec bin/render_page <page_id>
```

### Inspect block types

Two helpers are useful when extending block coverage:

```sh
# Dump the block-type distribution and tree for one page
bundle exec bin/sample_blocks <page_id>

# Survey block types across the entire workspace (checkpointed, resumable;
# writes out/block_survey.json)
bundle exec bin/survey_blocks
```

## Library API

The `bin/` scripts are thin wrappers over the library. The core pipeline:

```ruby
require "notion_to_obsidian"

Notion.configure { |c| c.token = ENV.fetch("NOTION_API_TOKEN") }

config  = NotionToObsidian::Config.new            # reads personal_pages.yml
client  = NotionToObsidian::Client.new(config: config)

objects = client.pages_and_databases             # crawl the workspace
path_map = NotionToObsidian::PathMap.new(objects)
assets   = NotionToObsidian::AssetResolver.new(vault_root: "vault")
renderer = NotionToObsidian::PageRenderer.new(path_map: path_map, asset_resolver: assets)
vault    = NotionToObsidian::Vault.new(root: "vault", client: client, path_map: path_map, renderer: renderer)

vault.export_all(
  pages:     objects.grep(NotionToObsidian::Page),
  databases: objects.grep(NotionToObsidian::Database)
)
```

Key classes:

| Class             | Responsibility                                              |
| ----------------- | ----------------------------------------------------------- |
| `Client`          | Notion API access (search, block children, page block tree) |
| `Config`          | Loads `personal_pages.yml`, flags personal roots            |
| `PathMap`         | Resolves each object's vault-relative path                  |
| `PageRenderer`    | Renders a block tree to Markdown                            |
| `AssetResolver`   | Downloads Notion-hosted assets and rewrites links           |
| `Vault`           | Writes pages/databases to `.md` files with frontmatter      |

## Testing

```sh
bundle exec rake
```

Runs the Minitest suite in `test/` (the default Rake task).

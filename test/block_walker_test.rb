require "test_helper"

class BlockWalkerTest < Minitest::Test
  def test_walk_does_not_recurse_into_child_database_blocks
    fetcher = static_fetcher(
      "root" => [block("db", type: "child_database", has_children: true)],
      "db"   => [block("inside", type: "paragraph")]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    refute blocks.first.key?("children")
  end

  def test_walk_does_not_recurse_into_child_page_blocks
    fetcher = static_fetcher(
      "root"  => [block("child", type: "child_page", has_children: true)],
      "child" => [block("nested", type: "paragraph")]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    refute blocks.first.key?("children")
  end

  def test_walk_does_not_recurse_when_has_children_is_false
    fetcher = static_fetcher(
      "root" => [block("leaf", type: "paragraph", has_children: false)]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    refute blocks.first.key?("children")
  end

  def test_walk_handles_deeply_nested_blocks
    fetcher = static_fetcher(
      "root"  => [block("a", type: "toggle", has_children: true)],
      "a"     => [block("b", type: "toggle", has_children: true)],
      "b"     => [block("c", type: "paragraph", has_children: false)]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    assert_equal "c", blocks.first["children"].first["children"].first["id"]
  end

  def test_walk_returns_top_level_blocks
    fetcher = static_fetcher(
      "root" => [block("a", type: "paragraph"), block("b", type: "heading_1")]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    assert_equal %w[a b], blocks.map { |x| x["id"] }
  end

  def test_walk_recurses_into_blocks_with_children
    fetcher = static_fetcher(
      "root"   => [block("toggle", type: "toggle", has_children: true)],
      "toggle" => [block("inner", type: "paragraph")]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    assert_equal "inner", blocks.first["children"].first["id"]
  end

  def test_walk_inlines_source_children_for_synced_block_copies
    copy = block("copy", type: "synced_block", has_children: false)
    copy["synced_block"] = { "synced_from" => { "type" => "block_id", "block_id" => "source" } }
    fetcher = static_fetcher(
      "root"   => [copy],
      "source" => [block("inside", type: "paragraph")]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    assert_equal "inside", blocks.first["children"].first["id"]
  end

  def test_walk_recurses_into_original_synced_block_children
    original = block("original", type: "synced_block", has_children: true)
    original["synced_block"] = { "synced_from" => nil }
    fetcher = static_fetcher(
      "root"     => [original],
      "original" => [block("inside", type: "paragraph")]
    )
    blocks = NotionToObsidian::BlockWalker.new(fetcher).walk("root")
    assert_equal "inside", blocks.first["children"].first["id"]
  end

  private

  def block(id, type:, has_children: false)
    { "id" => id, "type" => type, "has_children" => has_children }
  end

  def static_fetcher(map)
    ->(id) { map.fetch(id, []) }
  end
end

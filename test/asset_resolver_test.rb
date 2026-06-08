require "test_helper"
require "tmpdir"

class AssetResolverTest < Minitest::Test
  def test_resolve_captures_error_and_returns_nil_when_download_fails
    Dir.mktmpdir do |root|
      downloader = ->(_url, _target) { raise "network down" }
      resolver = NotionToObsidian::AssetResolver.new(vault_root: root, downloader: downloader)
      assert_nil resolver.resolve(block_id: "b1", url: "https://example.com/x.png")
      assert_equal 1, resolver.errors.size
      assert_includes resolver.errors.first[:error], "network down"
    end
  end

  def test_resolve_creates_assets_dir_at_initialization
    Dir.mktmpdir do |root|
      NotionToObsidian::AssetResolver.new(vault_root: root, downloader: ->(_, _) {})
      assert ::File.directory?(::File.join(root, "_assets"))
    end
  end

  def test_resolve_derives_extension_from_url_path_ignoring_query
    Dir.mktmpdir do |root|
      downloaded = nil
      downloader = ->(_url, target) { downloaded = target; ::File.write(target, "x") }
      resolver = NotionToObsidian::AssetResolver.new(vault_root: root, downloader: downloader)
      relative = resolver.resolve(block_id: "b1", url: "https://example.com/path/file.PNG?signed=1")
      assert_equal "_assets/b1.png", relative
      assert_equal ::File.join(root, "_assets", "b1.png"), downloaded
    end
  end

  def test_resolve_downloads_once_per_block_id
    Dir.mktmpdir do |root|
      calls = 0
      downloader = ->(_url, target) { calls += 1; ::File.write(target, "x") }
      resolver = NotionToObsidian::AssetResolver.new(vault_root: root, downloader: downloader)
      resolver.resolve(block_id: "b1", url: "https://example.com/x.png")
      resolver.resolve(block_id: "b1", url: "https://example.com/x.png")
      assert_equal 1, calls
    end
  end

  def test_resolve_returns_nil_for_empty_url
    Dir.mktmpdir do |root|
      resolver = NotionToObsidian::AssetResolver.new(vault_root: root, downloader: ->(_, _) {})
      assert_nil resolver.resolve(block_id: "b1", url: "")
      assert_nil resolver.resolve(block_id: "b1", url: nil)
    end
  end

  def test_resolve_returns_relative_path_under_assets_folder
    Dir.mktmpdir do |root|
      downloader = ->(_url, target) { ::File.write(target, "x") }
      resolver = NotionToObsidian::AssetResolver.new(vault_root: root, downloader: downloader)
      relative = resolver.resolve(block_id: "abc", url: "https://example.com/img.png")
      assert_equal "_assets/abc.png", relative
    end
  end
end

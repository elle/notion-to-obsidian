require "test_helper"
require "tempfile"

class ConfigTest < Minitest::Test
  def test_personal_root_includes_databases
    config_with(<<~YAML) do |config|
      databases:
        - title: "Recipes"
          id: "db-1"
          personal: true
    YAML
      assert config.personal_root?("db-1")
    end
  end

  def test_personal_root_returns_false_for_non_personal_page
    config_with(<<~YAML) do |config|
      pages:
        - title: "Team"
          id: "xyz-789"
          personal: false
    YAML
      refute config.personal_root?("xyz-789")
    end
  end

  def test_personal_root_returns_false_for_unknown_id
    config_with("pages: []") do |config|
      refute config.personal_root?("missing")
    end
  end

  def test_personal_root_returns_true_for_marked_personal_page
    config_with(<<~YAML) do |config|
      pages:
        - title: "Notes"
          id: "abc-123"
          personal: true
    YAML
      assert config.personal_root?("abc-123")
    end
  end

  private

  def config_with(yaml)
    Tempfile.create(["config", ".yml"]) do |file|
      file.write(yaml)
      file.close
      yield NotionToObsidian::Config.new(file.path)
    end
  end
end

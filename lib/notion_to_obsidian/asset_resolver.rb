module NotionToObsidian
  class AssetResolver
    ASSETS_FOLDER = "_assets".freeze

    attr_reader :errors

    def initialize(vault_root:, downloader: nil)
      @assets_dir = ::File.join(vault_root, ASSETS_FOLDER)
      @downloader = downloader || method(:default_download)
      @errors = []
      FileUtils.mkdir_p(@assets_dir)
    end

    def resolve(block_id:, url:)
      return nil if url.nil? || url.empty?
      filename = derive_filename(block_id, url)
      target = ::File.join(@assets_dir, filename)
      return relative_path(filename) if ::File.exist?(target)
      @downloader.call(url, target)
      relative_path(filename)
    rescue => e
      @errors << { block_id: block_id, url: url.split("?").first, error: e.message }
      nil
    end

    private

    def default_download(url, target)
      require "open-uri"
      URI.open(url, read_timeout: 30) do |io|
        ::File.binwrite(target, io.read)
      end
    end

    def derive_filename(block_id, url)
      path = URI(url).path
      ext = ::File.extname(path).downcase
      "#{block_id}#{ext}"
    end

    def relative_path(filename)
      "#{ASSETS_FOLDER}/#{filename}"
    end
  end
end

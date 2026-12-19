require "minitest/autorun"
require "tmpdir"
require_relative "../../../lib/ha2itat/database"
require_relative "../lib/mediacenter/database"

class MediacenterDatabaseTest < Minitest::Test
  def test_catalog_is_read_only_and_sorts_by_number
    Dir.mktmpdir do |root|
      catalog = Plugins::Mediacenter::Database::Adapter::File.new(root)
      assert_empty catalog.all
      assert_empty Dir.children(root)
      %w[10-ende 0-intro 2-zwei].each do |slug|
        dir = File.join(root, "media", "serie", slug)
        FileUtils.mkdir_p(dir)
        name = slug.split("-", 2).last
        File.write(File.join(dir, "#{name}-portrait-720p.mp4"), "video")
        File.symlink("/dev/null", File.join(dir, "#{name}.srt"))
      end
      assert_equal %w[0-intro 2-zwei 10-ende], catalog.all.map(&:slug)
      assert_equal ["intro-portrait-720p.mp4"], catalog.all.first.files
      assert_empty catalog.published
    end
  end
end

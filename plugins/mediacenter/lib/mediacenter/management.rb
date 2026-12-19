module Plugins::Mediacenter
  class Management
    def initialize(adapter)
      @adapter = adapter
    end

    def change(collection, slug, operation)
      chapter = @adapter.find(collection, slug)
      return false unless chapter

      File.open(chapter.directory) do |directory|
        directory.flock(File::LOCK_EX)
        chapter = @adapter.find(collection, slug)
        return false unless chapter

        case operation
        when "publish"
          File.open(chapter.marker, File::CREAT | File::EXCL | File::WRONLY, 0600) {} unless chapter.published?
        when "unpublish", "delete"
          File.unlink(chapter.marker) if chapter.published?
          if operation == "delete"
            chapter.files.each { |file| File.unlink(File.join(chapter.directory, file)) }
          end
        else
          return false
        end
      end
      true
    rescue Errno::ENOENT, Errno::EEXIST
      false
    end
  end
end

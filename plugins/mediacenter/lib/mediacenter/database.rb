module Plugins
  module Mediacenter
    Chapter = Struct.new(:collection, :slug, :directory, :files, keyword_init: true) do
      def videos
        files.grep(/\.mp4\z/)
      end

      def marker
        File.join(directory, ".published")
      end

      def published?
        !File.symlink?(marker) && File.file?(marker)
      end

      def url
        "/media/#{collection}/#{slug}"
      end
    end

    module Database
      extend Ha2itat::Database

      class Adapter
        class File < Ha2itat::Database::Adapter
          NAME = /\A[a-zA-Z0-9_-]+\z/
          CHAPTER = /\A\d+-([a-zA-Z0-9_-]+)\z/

          def initialize(path)
            @root = ::File.join(path, "media")
          end

          def all
            children(@root).grep(NAME).sort.flat_map do |collection|
              children(::File.join(@root, collection)).grep(CHAPTER)
                .sort_by { |slug| [slug.to_i, slug] }
                .filter_map { |slug| find(collection, slug) }
            end
          end

          def published
            all.select(&:published?)
          end

          def find(collection, slug)
            return unless NAME.match?(collection) && (match = CHAPTER.match(slug))
            parent = ::File.join(@root, collection)
            directory = ::File.join(parent, slug)
            return if [@root, parent, directory].any? { |dir| ::File.symlink?(dir) }

            names = ["", "-portrait"].flat_map do |orientation|
              %w[.mp4 -720p.mp4 .srt .ass].map { |suffix| match[1] + orientation + suffix }
            end
            files = names.select do |name|
              path = ::File.join(directory, name)
              !::File.symlink?(path) && ::File.file?(path)
            end
            return unless files.any? { |name| name.end_with?(".mp4") }

            Chapter.new(collection: collection, slug: slug, directory: directory, files: files)
          end

          private

          def children(path)
            return [] if ::File.symlink?(path)
            Dir.children(path)
          rescue Errno::ENOENT, Errno::ENOTDIR
            []
          end
        end
      end
    end
  end
end

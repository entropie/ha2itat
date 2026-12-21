module Plugins
  module Blog
    class VideoSeries
      RELEASE = %r{\A(https://snobdog\.de/media/([\w-]+))/(\d+)-[\w-]+/[^/]+\z}

      attr_reader :title, :episodes

      def self.release_for(post)
        return unless post&.template.to_s == "video"

        match = RELEASE.match(post.video_url.to_s.strip)
        match if match && match[3].to_i.positive?
      end

      def self.for(post)
        release = release_for(post)
        return unless release

        posts = post.adapter.by_template(:video).reject(&:draft?)
        members = posts.filter_map do |other|
          match = release_for(other)
          [match[3].to_i, other] if match && match[1] == release[1]
        end
        return if members.size < 2

        new(release, members.sort_by(&:first))
      end

      def initialize(release, members)
        @title = members.map { |_, post| post.series_title }.find { |name| !name.to_s.strip.empty? }
        @title ||= release[2].tr("_-", " ").capitalize
        @episodes = members.map(&:last)
      end
    end
  end
end

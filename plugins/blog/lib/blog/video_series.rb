module Plugins
  module Blog
    class VideoSeries
      RELEASE = %r{\A(https://snobdog\.de/media/([\w-]+))/(\d+)-[\w-]+/[^/]+\z}

      attr_reader :title, :episodes

      def self.for(post)
        release = RELEASE.match(post.video_url.to_s.strip)
        return unless release

        posts = Ha2itat.adapter(:blog).by_template(:video).reject(&:draft?)
        members = posts.filter_map do |other|
          match = RELEASE.match(other.video_url.to_s.strip)
          [match[3].to_i, other] if match && match[1] == release[1] && match[3].to_i.positive?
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

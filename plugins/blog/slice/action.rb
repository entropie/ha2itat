module Ha2itat::Slices::Blog
  class Action < Hanami::Action
    instance_eval(&Ha2itat::CD(:action))

    def by_slug(req)
      adapter.with_user(session_user(req)).by_slug(req.params[:slug])
    end

    def create_or_edit_post(req, res)
      post = by_slug(req)
      if req.post?
        params = req.params.to_hash

        template = params[:template]
        if template and template.strip.empty?
          params.delete(:template)
          params[:template] = nil
        end

        previous_title = params.delete(:original_series_title)
        previous_release = Plugins::Blog::VideoSeries.release_for(post)
        if previous_title && params[:series_title].to_s.strip == previous_title
          params.delete(:series_title)
        end

        pimg = params.delete(:image)
        post = adapter.update_or_create(params)

        if pimg
          adapter.upload(post, pimg[:tempfile])
        end
        release = Plugins::Blog::VideoSeries.release_for(post)
        if release && previous_release && release[1] == previous_release[1] && params.key?(:series_title) && !post.draft?
          series = Plugins::Blog::VideoSeries.for(post)
          title = params[:series_title].to_s.strip
          post.update(series_title: title.empty? ? nil : title)
        end
        adapter.with_user(session_user(req)).store(post)
        adapter.update_series_title(series, post) if series
        return post
      end
      post
    end

    def adapter
      Ha2itat.adapter(:blog)
    end
  end
end

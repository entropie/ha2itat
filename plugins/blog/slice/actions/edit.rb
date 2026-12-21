module Ha2itat::Slices
  module Blog
    module Actions
      class Edit < Action

        params do
          required(:title).filled(:string)
          required(:tags).filled(:string)
          required(:content).filled(:string)
          required(:slug).filled(:string)
          optional(:image).value(:string)
          optional(:template).value(:string)
          optional(:video_label).maybe(:string)
          optional(:series_title).maybe(:string)
          optional(:original_series_title).maybe(:string)
          optional(:video_url).maybe(:string)
          optional(:youtube_url).maybe(:string)
        end

        def handle(req, res)
          post = create_or_edit_post(req, res)
          res.render(view, post: post)
        end
      end
    end
  end
end

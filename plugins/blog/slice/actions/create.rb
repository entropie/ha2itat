module Ha2itat::Slices
  module Blog
    module Actions
      class Create < Action

        params do
          required(:title).filled(:string)
          required(:tags).filled(:string)
          required(:content).filled(:string)
          optional(:slug).value(:string)
          optional(:image).value(:string)
          optional(:template).value(:string)
          optional(:video_label).maybe(:string)
          optional(:series_title).maybe(:string)
          optional(:video_url).maybe(:string)
          optional(:youtube_url).maybe(:string)
        end

        def handle(req, res)
          # from ../action.rb
          create_or_edit_post(req, res)
        end
      end
    end
  end
end

module Ha2itat::Slices::Mediacenter::Actions
  class Index < Ha2itat::Slices::Mediacenter::Action
    def handle(_req, res)
      res.render(view, chapters: catalog.all)
    end
  end
end

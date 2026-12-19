module Ha2itat::Slices::Mediacenter::Actions
  class Preview < Ha2itat::Slices::Mediacenter::Action
    def handle(req, res)
      chapter = catalog.find(req.params[:collection], req.params[:slug])
      variant = req.params[:variant].to_s
      halt 404 unless chapter && variant.match?(/\A[0-3]\z/)
      file = chapter.videos[variant.to_i]
      halt 404 unless file
      # Only use a filename selected from the catalog, never a request path.
      res.unsafe_send_file(File.expand_path(file, chapter.directory))
    end
  end
end

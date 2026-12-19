module Ha2itat::Slices::Mediacenter::Actions
  class Change < Ha2itat::Slices::Mediacenter::Action
    def handle(req, res)
      params = req.params
      manager = Plugins::Mediacenter::Management.new(catalog)
      halt 404 unless manager.change(params[:collection], params[:slug], params[:operation])
      res.redirect_to path(:backend_mediacenter_index)
    end
  end
end

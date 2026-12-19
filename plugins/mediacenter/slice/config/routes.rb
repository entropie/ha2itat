module Ha2itat::Slices::Mediacenter
  class Routes < Hanami::Routes
    get "/", to: "index", as: :index
    get "/preview/:collection/:slug/:variant", to: "preview", as: :preview
    post "/change/:collection/:slug", to: "change", as: :change
  end
end

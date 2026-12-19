require 'mime/types'
module Ha2itat

  def self.module_routes
    slices = Hanami.app.slices.keys
    proc {

      if Ha2itat.quart.plugins.enabled?(:icons)
        slice :icons,           at: "/icons/"
      end

      if slices.include?(:backend)
        slice :backend,         at: "/backend"
      end

      if slices.include?(:user)
        slice :user,            at: "/backend/user"
      end

      if slices.include?(:snippets)
        slice :snippets,        at: "/backend/snippets"
        prefix = Ha2itat::C(:page_prefix)
        get "#{prefix}/:slug",            to: "pages.page", as: :page
        get "#{prefix}/:slug/*fragments", to: "pages.page", as: :page
      end

      if slices.include?(:booking)
        slice :booking,         at: "/backend/booking"
      end

      if slices.include?(:blog)
        slice :blog,            at: "/backend/blog"

        if slices.include?(:blogtools)
          slice :blogtools,     at: "/"
        end
      end

      if slices.include?(:tumblog)
        slice :tumblog,         at: "/" # scope is "/backend/tumblog"

        if slices.include?(:tumblogtools)
          slice :tumblogtools,  at: "/"
        end
      end

      if slices.include?(:zettel)
        slice :zettel,          at: "/" # scope is "/backend/zettel"
      end

      if slices.include?(:bagpipe)
        slice :bagpipe,         at: "/" # scope is "/backend/bagpipe"
      end

      if slices.include?(:galleries)
        # FIXME: ?
        get '/galleries/*path', to: Rack::Directory.new( Ha2itat.quart.media_path("public") ), as: :image
        slice :galleries,       at: "/backend/galleries"
      end

      if slices.include?(:i18n)
        slice :i18n,            at: "/backend/i18n"
      end

      if slices.include?(:entroment)
        slice :entroment,       at: "/" # scope is "/backend/entroment"
      end

      if slices.include?(:mediacenter)
        slice :mediacenter, at: "/backend/mediacenter"
      end

      if slices.include?(:polygram)
        slice :polygram,       at: "/"
        get '/polygram/*path', to: Rack::Files.new( Ha2itat.quart.media_path("polygram") )
      end

    }
  end

end

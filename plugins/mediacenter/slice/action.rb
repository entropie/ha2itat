module Ha2itat::Slices::Mediacenter
  class Action < Hanami::Action
    instance_eval(&Ha2itat::CD(:action))
    before :require_admin

    def require_admin(req, res)
      res.headers["Cache-Control"] = "private, no-store"
      halt 403 unless session_user(req)&.admin?
    end

    def catalog
      Ha2itat.adapter(:mediacenter)
    end
  end
end

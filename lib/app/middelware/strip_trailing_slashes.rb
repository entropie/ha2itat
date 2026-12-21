module Ha2itat
  module Middleware
    class StripTrailingSlash
      def initialize(app, router: nil)
        @app = app
        @router = router
      end

      def call(env)
        path = env["PATH_INFO"].to_s
        return @app.call(env) unless path.end_with?("/") && path != "/"

        canonical = path.sub(%r{/+\z}, "")
        location = "#{env['SCRIPT_NAME']}#{canonical}"
        query = env["QUERY_STRING"].to_s
        # Only redirect to a local path, even for malformed request targets.
        return @app.call(env) unless location.start_with?("/") && !location.start_with?("//")
        return @app.call(env) if location.match?(/[\\?#[:cntrl:]]/) || query.match?(/[[:cntrl:]]/)

        # Recognition can modify PATH_INFO for mounted apps. Leave the real request intact.
        router = @router || Hanami.app.router
        return @app.call(env) if router.recognize(env.dup).routable?
        return @app.call(env) unless router.recognize(env.merge("PATH_INFO" => canonical)).routable?

        location << "?" << query unless query.empty?
        [307, { "Location" => location, "Cache-Control" => "no-store", "Content-Length" => "0" }, []]
      end
    end
  end
end

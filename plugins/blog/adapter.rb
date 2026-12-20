Ha2itat.add_adapter(:blog, Plugins::Blog)

Hanami.app.config.middleware.use Plugins::Blog::Export

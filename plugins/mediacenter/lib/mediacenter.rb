require_relative "mediacenter/database"
require_relative "mediacenter/management"

module Plugins::Mediacenter
  def self.get_default_adapter_initialized
    Database::Adapter.const_get(Ha2itat.default_adapter).new(Ha2itat.media_path)
  end
end

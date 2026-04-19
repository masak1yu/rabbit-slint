require_relative "config"
require_relative "gettext"
require_relative "version"
require_relative "error"
require_relative "logger"

module Rabbit
  TMP_DIR_NAME = ".tmp"

  @@logger = nil

  class << self
    def logger
      @@logger ||= Logger.default
    end

    def logger=(logger)
      @@logger = logger
    end
  end
end

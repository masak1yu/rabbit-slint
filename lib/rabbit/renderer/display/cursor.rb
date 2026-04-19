require_relative "../../cursor-manager"

module Rabbit
  module Renderer
    module Display
      module Cursor
        include CursorManager

        def initialize(canvas)
          super
          init_cursor_manager
        end
      end
    end
  end
end

module Rabbit
  module Renderer
    module Display
      module ScrollHandler
        ScrollEvent = Struct.new(:direction)

        def initialize(*args, &block)
          super
          init_scroll_handler
        end

        def handle_slint_scroll(delta_y)
          return if delta_y.abs < 0.1

          direction = delta_y > 0 ? :up : :down
          scroll_event = ScrollEvent.new(direction)
          handled = call_hook_procs(@scroll_hook_procs, scroll_event)
          unless handled
            if direction == :up
              @canvas.activate("PreviousSlide")
            else
              @canvas.activate("NextSlide")
            end
          end
        end

        private

        def init_scroll_handler
        end

        def set_scroll_event(widget)
          # wired via Frame callbacks
        end
      end
    end
  end
end

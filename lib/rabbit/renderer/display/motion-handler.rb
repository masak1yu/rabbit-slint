module Rabbit
  module Renderer
    module Display
      module MotionHandler
        def handle_slint_mouse_move(x, y)
          call_hook_procs(@motion_notify_hook_procs, x, y)
        end

        private

        def set_motion_event(widget)
          # wired via Frame callbacks
        end
      end
    end
  end
end

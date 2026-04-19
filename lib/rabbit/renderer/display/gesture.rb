module Rabbit
  module Renderer
    module Display
      module Gesture
        def initialize(*args, &block)
          super
        end

        def gesturing?
          false
        end

        def draw_gesture; end

        def init_gesture_actions; end

        private

        def init_gesture; end
      end
    end
  end
end

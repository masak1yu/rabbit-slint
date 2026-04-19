module Rabbit
  module Renderer
    module Display
      module Spotlight
        def initialize(canvas)
          super
          @spotlighting = false
          @spotlight_center_x = nil
          @spotlight_center_y = nil
          @spotlight_radius_ratio = 0.1
        end

        def toggle_spotlight
          @spotlighting = !@spotlighting
          queue_draw
        end

        def spotlighting?
          @spotlighting
        end

        private

        def draw_spotlight
          return unless spotlighting?
          radius = width * @spotlight_radius_ratio
          base = [
            @spotlight_center_x - radius / 8,
            @spotlight_center_y,
            radius / 6,
            @spotlight_center_x + radius / 8,
            @spotlight_center_y,
            radius,
          ]
          color_stops = [
            [0, 1, 1, 1, 0],
            [0.7, 0, 0, 0, 0.8],
            [1, 0, 0, 0, 0.8],
          ]
          params = {
            :pattern => {
              :type => :radial,
              :base => base,
              :color_stops => color_stops,
            }
          }
          draw_rectangle(true, 0, 0, size.real_width, size.real_height, nil, params)
        end
      end
    end
  end
end

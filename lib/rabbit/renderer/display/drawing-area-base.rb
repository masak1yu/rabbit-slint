require_relative "drawing-area-primitive"
require_relative "menu"
require_relative "progress"
require_relative "mask"
require_relative "search"
require_relative "gesture"
require_relative "graffiti"
require_relative "button-handler"
require_relative "motion-handler"
require_relative "scroll-handler"
require_relative "info"
require_relative "spotlight"
require_relative "magnifier"

module Rabbit
  module Renderer
    module Display
      module DrawingAreaBase
        include DrawingAreaPrimitive

        include Menu
        include Graffiti
        include Mask
        include Progress
        include Search
        include Gesture
        include ButtonHandler
        include MotionHandler
        include ScrollHandler
        include Info
        include Spotlight
        include Magnifier

        def initialize(canvas)
          @caching = nil
          @need_reload_theme = false
          super
        end

        def update_size(width, height)
          super
          @mask = nil
          set_hole
          reload_theme if @size
        end

        def post_apply_theme
          if @need_reload_theme
            @need_reload_theme = false
            reload_theme
          else
            super
            update_menu
          end
        end

        def post_move(old_index, index)
          update_title
          reset_adjustment
          clear_graffiti
          super
        end

        def post_fullscreen
          super
          update_menu
        end

        def post_unfullscreen
          super
          update_menu
        end

        def post_iconify
          super
          update_menu
        end

        def pre_parse
          super
          update_menu
        end

        def post_parse
          super
          clear_button_handler
          update_title
          update_menu
          if @need_reload_theme
            @need_reload_theme = false
            reload_theme
          end
        end

        def index_mode_on; super; end
        def index_mode_off; super; end

        def pre_toggle_index_mode
          super
          Utils.process_pending_events
        end

        def post_toggle_index_mode
          @canvas.activate("ClearGraffiti")
          update_menu
          update_title
          super
        end

        def pre_print(n_slides); start_progress(n_slides); end

        def printing(i)
          update_progress(i)
          !@canvas.quitted?
        end

        def post_print(canceled); end

        def pre_to_pixbuf(n_slides)
          super
          start_progress(n_slides)
          @pixbufing_size = [width, height]
        end

        def to_pixbufing(i)
          update_progress(i)
          continue = @pixbufing_size == [width, height] &&
            !@canvas.quitted? && !@canvas.applying?
          super or continue
        end

        def post_to_pixbuf(canceled)
          super
          end_progress
        end

        def cache_all_slides
          pre_cache_all_slides(@canvas.n_slides)
          canceled = false
          @canvas.slides.each_with_index do |slide, i|
            @canvas.change_current_index(i) do
              compile_slide(slide)
            end
            unless caching_all_slides(i)
              canceled = true
              break
            end
          end
          post_cache_all_slides(canceled)
        end

        def pre_cache_all_slides(n_slides)
          @caching = true
          @caching_size = [width, height]
          start_progress(n_slides)
        end

        def caching_all_slides(i)
          update_progress(i)
          @caching_size == [width, height] &&
            !@canvas.quitted? && !@canvas.applying?
        end

        def post_cache_all_slides(canceled)
          end_progress
          @caching = false
          return if @canvas.quitted?
          if canceled
            reload_theme
          else
            queue_draw
          end
        end

        def confirm(message)
          $stderr.puts("Rabbit: #{message} [y/N]")
          true
        end

        def reload_theme(&callback)
          if @canvas.applying?
            @need_reload_theme = true
          else
            super
          end
        end

        def reload_source(&callback)
          if @canvas.need_reload_source?
            callback ||= Utils.process_pending_events_proc
            begin
              @canvas.reload_source(callback)
            rescue
              Rabbit.logger.error($!)
            end
          end
        end

        def attach_to(window, container = nil, &block)
          super
          init_menu
          init_gesture_actions
          @area.show
          attach_menu(@window)
        end

        def detach
          detach_menu(@window)
          super
        end

        def toggle_whiteout
          super
          queue_draw
        end

        def toggle_blackout
          super
          queue_draw
        end

        def reset_adjustment
          super
          queue_draw
        end

        def post_init_gui; end

        def draw_slide(slide, simulation, &block)
          super do |*args|
            block.call(*args)
            magnify { block.call(*args) } unless simulation
          end
        end

        private

        def paint(color_name)
          color = Color.parse(color_name)
          @context.save do
            @context.set_source_rgba(*color.to_a)
            @context.paint
          end
        end

        def draw(widget)
          reload_source unless @caching
          if whiteouting?
            paint("white")
          elsif blackouting?
            paint("black")
          else
            super
            draw_graffiti
            draw_gesture
            draw_spotlight
          end
        end

        def init_drawing_area
          super
          set_button_event(@area)
          set_motion_event(@area)
          set_scroll_event(@area)
        end
      end
    end
  end
end

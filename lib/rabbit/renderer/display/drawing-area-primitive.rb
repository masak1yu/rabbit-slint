require "tmpdir"
require "cairo"
require "pango"
require_relative "../../gtk"
require_relative "../../utils"
require_relative "../engine"
require_relative "base"
require_relative "cursor"

module Rabbit
  module Renderer
    module Display
      module DrawingAreaPrimitive
        include Base
        include Cursor

        # Proxy that forwards queue_draw to the renderer.
        # Satisfies @area.queue_draw calls in drawing-area-base.rb without GTK.
        class AreaProxy
          def initialize(renderer)
            @renderer = renderer
          end
          def queue_draw
            @renderer.queue_draw
          end
          def show; end
          def hide; end
          def create_pango_context
            Pango::CairoFontMap.default.create_context
          end
          def create_pango_layout(text)
            layout = Pango::Layout.new(create_pango_context)
            layout.text = text
            layout
          end
        end

        attr_accessor :filename

        def initialize(canvas)
          super
          @filename = nil
          @slint_tmp_dir = nil
          @slint_frame_idx = 0
          @current_slint_image = nil
          clear_compiled_slides
          init_drawing_area
        end

        def widget
          @area
        end

        def clear_slide
          super
          clear_compiled_slide
          queue_draw
        end

        def post_fullscreen
          update_cursor(:none, true)
          clear_compiled_slides
        end

        def post_unfullscreen
          update_cursor(nil, true)
          update_menu
        end

        def post_iconify; end

        def post_apply_theme
          clear_compiled_slides
          queue_draw
        end

        def post_move(old_index, index)
          queue_draw
        end

        def post_move_in_slide(old_index, index)
          queue_draw
        end

        def pre_parse; end

        def post_parse
          clear_compiled_slides
          update_cursor(:none, true)
        end

        def pre_toggle_index_mode; end

        def post_toggle_index_mode
          queue_draw
        end

        def pre_to_pixbuf(n_slides); end
        def to_pixbufing(i); true; end
        def post_to_pixbuf(canceled); end

        def index_mode_on
          keep_cursor(:index)
          update_cursor(nil, true)
        end

        def index_mode_off
          restore_cursor(:index)
        end

        def display?
          true
        end

        def attach_to(window, container = nil)
          super
          w = @window.respond_to?(:width) ? @window.width : (@base_width || 800)
          h = @window.respond_to?(:height) ? @window.height : (@base_height || 600)
          set_default_size(w, h) if @base_width && @base_height
          @container.on_get_slide_image { @current_slint_image } if @container
        end

        def update_size(w, h)
          return if @real_width == w && @real_height == h
          @real_width = w
          @real_height = h
          @size_dirty = true
          queue_draw
        end

        def redraw
          queue_draw
        end

        def queue_draw
          $stderr.puts "QUEUE_DRAW: can=#{can_draw?} rw=#{@real_width} rh=#{@real_height} bw=#{@base_width} bh=#{@base_height} container=#{@container.class}"
          return unless can_draw?
          do_paint(@real_width, @real_height)
        end

        def create_pango_context
          context = Pango::CairoFontMap.default.create_context
          set_font_resolution(context)
          context
        end

        def create_pango_layout(text)
          layout = Pango::Layout.new(create_pango_context)
          layout.text = text
          layout
        end

        private

        def can_draw?
          @real_width && @real_width > 0 &&
            @real_height && @real_height > 0 &&
            @base_width && @base_height &&
            !@container.nil?
        end

        def init_drawing_area
          @area = AreaProxy.new(self)
          clear_compiled_slides
        end

        def do_paint(w, h)
          $stderr.puts "DO_PAINT: #{w}x#{h} slide=#{@canvas.current_index}"
          surface = ::Cairo::ImageSurface.new(::Cairo::FORMAT_ARGB32, w.to_i, h.to_i)
          context = ::Cairo::Context.new(surface)
          init_context(context)
          draw(nil)
          finish_renderer
          export_to_slint(surface)
          $stderr.puts "DO_PAINT: done"
        rescue => e
          $stderr.puts "DO_PAINT ERROR: #{e.class}: #{e.message}"
          $stderr.puts e.backtrace.first(5).join("\n")
          Rabbit.logger.warn("Slint paint error: #{e.message}")
          Rabbit.logger.warn(e.backtrace.first(5).join("\n"))
        ensure
          surface&.destroy rescue nil
        end

        def export_to_slint(surface)
          @slint_frame_idx += 1
          w = surface.width
          h = surface.height
          stride = surface.stride
          data = surface.data
          @current_slint_image = Slint::Image.from_cairo_argb32(w, h, data, stride)
          $stderr.puts "EXPORT: slide=#{@canvas.current_index} #{w}x#{h} frame=#{@slint_frame_idx}"
          @container.force_repaint if @container
        end

        def draw(widget)
          draw_current_slide
        end

        def draw_current_slide
          slide = @canvas.current_slide
          if slide
            begin
              compile_slide(slide) unless compiled_slide?(slide)
              slide.draw(@canvas, false)
            rescue => e
              Rabbit.logger.warn(e)
            end
          end
        end

        def clear_compiled_slide(slide = nil)
          @compiled_slides.delete(slide || @canvas.current_slide)
        end

        def clear_compiled_slides
          @compiled_slides = {}
        end

        def compiled_slide?(slide)
          @compiled_slides.key?(slide)
        end

        def compile_slide(slide)
          @compiled_slides[slide] = true
          slide.draw(@canvas, true)
        end

        def reload_theme(&callback)
          callback ||= Utils.process_pending_events_proc
          @canvas.activate("ReloadTheme", &callback)
        end

        def grab; end
        def ungrab; end

        def set_map; end

        def depth
          32
        end

        def set_surface(surface)
          # No GDK surface in Slint - override to prevent errors
          @real_width  ||= @base_width || 800
          @real_height ||= @base_height || 600
          @size_dirty = true
        end
      end
    end
  end
end

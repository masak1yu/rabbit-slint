require "forwardable"
require_relative "gtk"
require_relative "rabbit"
require_relative "utils"

module Rabbit
  class Frame
    extend Forwardable

    SLINT_UI_PATH = File.expand_path("../../ui/main.slint", __dir__)

    def_delegators(:@canvas, :apply_theme, :theme_name)
    def_delegators(:@canvas, :saved_image_type=, :saved_image_base_name=)
    def_delegators(:@canvas, :save_as_image, :each_slide_pixbuf)
    def_delegators(:@canvas, :print, :filename=)
    def_delegators(:@canvas, :output_html=, :output_index_html=)
    def_delegators(:@canvas, :rss_base_uri=, :use_gl?, :use_gl=)

    attr_reader :window
    attr_accessor :geometry

    def initialize(canvas)
      @canvas = canvas
      @geometry = nil
      @component = nil
      @key_handler = nil
      @fullscreen = false
      @main_window = false
      @width = 800
      @height = 600
    end

    def destroyed?
      @component.nil?
    end

    def quit
      @component = nil
      ::Slint.quit_event_loop
      true
    end

    def width
      @width
    end

    def height
      @height
    end

    def parse(source, callback = nil, &block)
      @canvas.parse(source, callback, &block)
    end

    def fullscreen
      @fullscreen = true
    end

    def unfullscreen
      @fullscreen = false
    end

    def toggle_fullscreen
      @fullscreen ? unfullscreen : fullscreen
    end

    def fullscreen?
      @fullscreen
    end

    def main_window?
      @main_window
    end

    def update_title(new_title)
      # title property not exposed in this Slint version
    end

    def init_gui(width, height, main_window, _window_type = nil)
      @width = width
      @height = height
      @main_window = main_window
      init_window(width, height)
      @canvas.post_init_gui
    end

    def fullscreen_available?; true; end
    def iconify_available?; true; end

    def toggle_terminal; end
    def in_terminal?; false; end

    def register_key_handler(handler)
      @key_handler = handler
    end

    def slint_component
      @component
    end

    private

    def init_window(width, height)
      ns = ::Slint.load_file(SLINT_UI_PATH)
      @component = ns::RabbitWindow.new

      setup_callbacks
      @component.show

      @canvas.attach_to(self, self, @component)
    end

    def setup_callbacks
      @component.on_close_event do
        @canvas.quit
      end

      @component.on_window_size_changed do |w, h|
        next if w == 0 || h == 0
        @width = w
        @height = h
        @canvas.renderer.update_size(w, h) if @canvas.renderer
      end

      @component.on_key_pressed_event do |key, shift, ctrl, alt|
        if @key_handler
          @key_handler.handle_key(key, shift, ctrl, alt)
        end
      end

      @component.on_pointer_pressed_event do |x, y, button|
        @canvas.renderer.handle_slint_pointer_pressed(x, y, button) if @canvas.renderer.respond_to?(:handle_slint_pointer_pressed)
      end

      @component.on_pointer_released_event do |x, y, button|
        @canvas.renderer.handle_slint_pointer_released(x, y, button) if @canvas.renderer.respond_to?(:handle_slint_pointer_released)
      end

      @component.on_scroll_event do |delta_y|
        @canvas.renderer.handle_slint_scroll(delta_y) if @canvas.renderer.respond_to?(:handle_slint_scroll)
      end
    end
  end

  class NullFrame
    def update_title(title); end
    def geometry; nil; end
    def geometry=(g); end
    def quit; end
    def fullscreen_available?; false; end
    def iconify_available?; false; end
    def toggle_terminal; end
    def in_terminal?; false; end
    def fullscreen?; false; end
  end
end

require_relative "../rabbit"

module Rabbit
  module Renderer
    class Color < Struct.new(:red, :green, :blue, :alpha)
      NAMED_COLORS = {
        "black"   => [0.0,  0.0,  0.0,  1.0],
        "white"   => [1.0,  1.0,  1.0,  1.0],
        "red"     => [1.0,  0.0,  0.0,  1.0],
        "green"   => [0.0,  0.502, 0.0, 1.0],
        "blue"    => [0.0,  0.0,  1.0,  1.0],
        "yellow"  => [1.0,  1.0,  0.0,  1.0],
        "cyan"    => [0.0,  1.0,  1.0,  1.0],
        "magenta" => [1.0,  0.0,  1.0,  1.0],
        "gray"    => [0.502, 0.502, 0.502, 1.0],
        "grey"    => [0.502, 0.502, 0.502, 1.0],
        "orange"  => [1.0,  0.647, 0.0, 1.0],
        "purple"  => [0.502, 0.0,  0.502, 1.0],
        "transparent" => [0.0, 0.0, 0.0, 0.0],
      }.freeze

      class << self
        def parse(*args)
          new(*args)
        end
      end

      def initialize(*args)
        case args.size
        when 1
          case args[0]
          when String
            super(*parse_string(args[0]))
          when Color
            super(*args[0].to_a)
          else
            super(*(args[0].to_a rescue [0.0, 0.0, 0.0, 1.0]))
          end
        else
          super(*args)
        end
      end

      def to_s
        values = to_a.collect {|x| (x * 65535).ceil}
        "#%04X%04X%04X%04X" % values
      end

      def to_a
        [red, green, blue, alpha]
      end

      def to_gdk_format
        to_s
      end

      def to_css_rgba
        r = (red   * 100).ceil
        g = (green * 100).ceil
        b = (blue  * 100).ceil
        a = alpha || 1.0
        "rgba(#{r}%, #{g}%, #{b}%, #{a})"
      end

      private
      HEX = "(?i:[a-z0-9])"

      def parse_string(text)
        case text.strip
        when /\A\#(#{HEX})(#{HEX})(#{HEX})(#{HEX})?\z/
          normalize_rgba($1, $2, $3, $4, 16 ** 1 - 1)
        when /\A\#(#{HEX}{2})(#{HEX}{2})(#{HEX}{2})(#{HEX}{2})?\z/
          normalize_rgba($1, $2, $3, $4, 16 ** 2 - 1)
        when /\A\#(#{HEX}{4})(#{HEX}{4})(#{HEX}{4})(#{HEX}{4})?\z/
          normalize_rgba($1, $2, $3, $4, 16 ** 4 - 1)
        else
          named = NAMED_COLORS[text.downcase.strip]
          named || [0.0, 0.0, 0.0, 1.0]
        end
      end

      def normalize_rgba(r, g, b, a, max)
        red   = r.hex / max.to_f
        green = g.hex / max.to_f
        blue  = b.hex / max.to_f
        alpha = a ? a.hex / max.to_f : 1.0
        [red, green, blue, alpha]
      end
    end
  end
end

# GLib/GTK compatibility shim for Slint.
# Provides GLib::Timeout, GLib::Idle, GLib::Source using Slint::Timer.
# Does NOT load gtk3/gtk4/glib2.
require "slint"

module GLib
  def self.application_name=(name); end

  module Source
    REMOVE   = false
    CONTINUE = true

    def self.remove(timer)
      timer&.stop
    end
  end

  module Timeout
    def self.add(interval_ms, _priority = nil, &block)
      timer = ::Slint::Timer.new
      cb = proc do
        result = block.call
        timer.stop if result == false
      end
      timer.start_repeated(interval_ms / 1000.0, cb)
      timer
    end

    def self.add_seconds(interval_s, _priority = nil, &block)
      add(interval_s * 1000, &block)
    end
  end

  module Idle
    def self.add(_priority = nil, &block)
      ::Slint.invoke_from_event_loop(proc { block.call })
      nil
    end
  end
end

module Gtk
  def self.idle_add(&block)
    GLib::Idle.add(&block)
  end

  module AccelFlags
    VISIBLE = 0x01
  end

  module ResponseType
    OK     = 0
    CANCEL = 1
    CLOSE  = 2
  end

  module Stock
    OK     = "gtk-ok"
    CANCEL = "gtk-cancel"
    CLOSE  = "gtk-close"
    CLEAR  = "gtk-clear"
    OPEN   = "gtk-open"
  end
end

module Gdk
  module EventType
    BUTTON_PRESS = :button_press

    def self.const_defined?(name)
      name.to_sym == :BUTTON_PRESS
    end
  end

  module ScrollDirection
    UP   = :up
    DOWN = :down
  end

  class ModifierType
    def to_i; 0; end
    def control_mask?; false; end
  end
end

module Gio
  class BytesIcon
    def initialize(bytes); end
  end
end

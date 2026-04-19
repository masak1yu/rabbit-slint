require_relative "gtk"
require_relative "keys"

module Rabbit
  class KeyHandler
    def initialize(canvas, window)
      @canvas = canvas
      @window = window
      @key_map        = {}   # key_string => action_name
      @shift_key_map  = {}
      @ctrl_key_map   = {}
      @alt_key_map    = {}
      @user_key_map   = {}
      init_keys
      window.register_key_handler(self) if window.respond_to?(:register_key_handler)
    end

    def handle_key(key, shift, ctrl, alt)
      base = letter?(key) ? key.downcase : key

      if shift && ctrl && alt
        action = @shift_key_map[base] # reuse shift for combined
      elsif ctrl && alt
        action = @ctrl_key_map[base]  # best effort
      elsif shift
        action = @shift_key_map[base]
      elsif ctrl
        action = @ctrl_key_map[base]
      elsif alt
        action = @alt_key_map[base]
      else
        action = @key_map[base] || @user_key_map[base]
      end

      if action
        if action.respond_to?(:call)
          action.call
        else
          @canvas.activate(action)
        end
        true
      else
        digit_navigation(key, shift, ctrl, alt)
      end
    end

    def connect_key(key, modifier, _flags, &block)
      @user_key_map[key] = block
    end

    def disconnect_key(key, modifier)
      @user_key_map.delete(key)
    end

    def clear
      @user_key_map.clear
    end

    def detach; end
    def pre_terminal; end
    def post_terminal; end

    private

    def letter?(key)
      key.length == 1 && key =~ /[a-zA-Z]/
    end

    def digit_navigation(key, shift, ctrl, alt)
      return false unless key.length == 1 && key =~ /\d/
      digit = key.to_i
      index = digit
      index += 10 if ctrl
      index += 20 if alt
      @canvas.activate("JumpToSlide", index)
      true
    end

    def map_keys(map, action, keys)
      keys.each { |k| map[k] = action }
    end

    def init_keys
      map_keys(@key_map, "Quit",             Keys::QUIT_KEYS)
      map_keys(@key_map, "Next",             Keys::MOVE_TO_NEXT_KEYS)
      map_keys(@key_map, "NextSlide",        Keys::MOVE_TO_NEXT_SLIDE_KEYS)
      map_keys(@key_map, "Previous",         Keys::MOVE_TO_PREVIOUS_KEYS)
      map_keys(@key_map, "PreviousSlide",    Keys::MOVE_TO_PREVIOUS_SLIDE_KEYS)
      map_keys(@key_map, "FirstSlide",       Keys::MOVE_TO_FIRST_KEYS)
      map_keys(@key_map, "LastSlide",        Keys::MOVE_TO_LAST_KEYS)
      map_keys(@key_map, "ToggleFullscreen", Keys::TOGGLE_FULLSCREEN_KEYS)
      map_keys(@key_map, "ReloadTheme",      Keys::RELOAD_THEME_KEYS)
      map_keys(@key_map, "SaveAsImage",      Keys::SAVE_AS_IMAGE_KEYS)
      map_keys(@key_map, "Iconify",          Keys::ICONIFY_KEYS)
      map_keys(@key_map, "ToggleIndexMode",  Keys::TOGGLE_INDEX_MODE_KEYS)
      map_keys(@key_map, "CacheAllSlides",   Keys::CACHE_ALL_SLIDES_KEYS)
      map_keys(@key_map, "SearchSlideForward",     Keys::SEARCH_SLIDE_FORWARD_KEYS)
      map_keys(@key_map, "SearchSlideBackward",    Keys::SEARCH_SLIDE_BACKWARD_KEYS)
      map_keys(@key_map, "SearchSlideForwardNext", Keys::SEARCH_SLIDE_FORWARD_NEXT_KEYS)

      map_keys(@shift_key_map, "ToggleWhiteout",          Keys::Shift::WHITE_OUT_KEYS)
      map_keys(@shift_key_map, "ToggleBlackout",          Keys::Shift::BLACK_OUT_KEYS)
      map_keys(@shift_key_map, "ExpandHole",              Keys::Shift::EXPAND_HOLE_KEYS)
      map_keys(@shift_key_map, "NarrowHole",              Keys::Shift::NARROW_HOLE_KEYS)
      map_keys(@shift_key_map, "ToggleGraffitiMode",      Keys::Shift::TOGGLE_GRAFFITI_MODE_KEYS)
      map_keys(@shift_key_map, "SearchSlideBackwardNext", Keys::Shift::SEARCH_SLIDE_BACKWARD_NEXT_KEYS)
      map_keys(@shift_key_map, "ToggleInfoWindow",        Keys::Shift::TOGGLE_INFO_WINDOW_KEYS)

      map_keys(@ctrl_key_map, "ClearSlide",               Keys::Control::CLEAR_SLIDE_KEYS)
      map_keys(@ctrl_key_map, "Print",                    Keys::Control::PRINT_KEYS)
      map_keys(@ctrl_key_map, "UndoGraffiti",             Keys::Control::UNDO_GRAFFITI_KEYS)
      map_keys(@ctrl_key_map, "ClearGraffiti",            Keys::Control::CLEAR_GRAFFITI_KEYS)
      map_keys(@ctrl_key_map, "SearchSlideForward",       Keys::Control::SEARCH_SLIDE_FORWARD_KEYS)
      map_keys(@ctrl_key_map, "SearchSlideBackward",      Keys::Control::SEARCH_SLIDE_BACKWARD_KEYS)
      map_keys(@ctrl_key_map, "SearchSlideForwardNext",   Keys::Control::SEARCH_SLIDE_FORWARD_NEXT_KEYS)
      map_keys(@ctrl_key_map, "SearchSlideBackwardNext",  Keys::Control::SEARCH_SLIDE_BACKWARD_NEXT_KEYS)
      map_keys(@ctrl_key_map, "StopSlideSearch",          Keys::Control::STOP_SLIDE_SEARCH_KEYS)

      map_keys(@alt_key_map, "ResetAdjustment", Keys::Alt::RESET_ADJUSTMENT_KEYS)
      map_keys(@alt_key_map, "ResetTimer",      Keys::Alt::RESET_TIMER_KEYS)
    end
  end
end

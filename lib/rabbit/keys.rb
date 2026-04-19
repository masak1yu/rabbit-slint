# Slint key string constants (Unicode PUA for special keys)
require_relative "gtk"

module Rabbit
  module Keys
    # Special key strings sent by Slint
    KEY_UP       = "\u{F700}"
    KEY_DOWN     = "\u{F701}"
    KEY_LEFT     = "\u{F702}"
    KEY_RIGHT    = "\u{F703}"
    KEY_F1       = "\u{F704}"
    KEY_F2       = "\u{F705}"
    KEY_F3       = "\u{F706}"
    KEY_F4       = "\u{F707}"
    KEY_F5       = "\u{F708}"
    KEY_F6       = "\u{F709}"
    KEY_F7       = "\u{F70A}"
    KEY_F8       = "\u{F70B}"
    KEY_F9       = "\u{F70C}"
    KEY_F10      = "\u{F70D}"
    KEY_F11      = "\u{F70E}"
    KEY_F12      = "\u{F70F}"
    KEY_HOME     = "\u{F729}"
    KEY_END      = "\u{F72B}"
    KEY_PAGE_UP  = "\u{F72C}"
    KEY_PAGE_DOWN = "\u{F72D}"

    KEY_BACKSPACE = "\u{0008}"
    KEY_TAB       = "\u{0009}"
    KEY_RETURN    = "\u{000D}"
    KEY_ESCAPE    = "\u{001B}"
    KEY_DELETE    = "\u{007F}"
    KEY_SPACE     = " "

    QUIT_KEYS = [KEY_ESCAPE, "q"]

    MOVE_TO_NEXT_KEYS = [
      "n", "f", "j", "l",
      KEY_PAGE_DOWN, KEY_TAB, KEY_RETURN,
      KEY_SPACE, "+",
    ]

    MOVE_TO_NEXT_SLIDE_KEYS = [KEY_RIGHT, KEY_DOWN]

    MOVE_TO_PREVIOUS_KEYS = [
      "p", "b", "h", "k",
      KEY_PAGE_UP, KEY_BACKSPACE, KEY_DELETE, "-",
    ]

    MOVE_TO_PREVIOUS_SLIDE_KEYS = [KEY_LEFT, KEY_UP]

    MOVE_TO_FIRST_KEYS = ["a", KEY_HOME, "<"]
    MOVE_TO_LAST_KEYS  = ["e", KEY_END, ">", "$"]

    TOGGLE_FULLSCREEN_KEYS = [KEY_F5, KEY_F10, KEY_F11]
    RELOAD_THEME_KEYS      = ["t", "r"]
    SAVE_AS_IMAGE_KEYS     = ["s"]
    ICONIFY_KEYS           = ["z"]
    TOGGLE_INDEX_MODE_KEYS = ["i"]
    CACHE_ALL_SLIDES_KEYS  = ["c"]
    SEARCH_SLIDE_FORWARD_KEYS  = ["/"]
    SEARCH_SLIDE_BACKWARD_KEYS = ["?"]
    SEARCH_SLIDE_FORWARD_NEXT_KEYS = ["n"]
    STOP_SLIDE_SEARCH_KEYS = [KEY_ESCAPE]

    module Shift
      WHITE_OUT_KEYS = ["w"]
      BLACK_OUT_KEYS = ["b"]
      EXPAND_HOLE_KEYS = ["e"]
      NARROW_HOLE_KEYS = ["n"]
      TOGGLE_GRAFFITI_MODE_KEYS = ["g"]
      SEARCH_SLIDE_BACKWARD_NEXT_KEYS = ["n"]
      TOGGLE_INFO_WINDOW_KEYS = ["i"]
    end

    module Control
      CLEAR_SLIDE_KEYS  = ["l"]
      PRINT_KEYS        = ["p"]
      UNDO_GRAFFITI_KEYS  = ["z"]
      CLEAR_GRAFFITI_KEYS = ["l"]
      SEARCH_SLIDE_FORWARD_KEYS  = ["s"]
      SEARCH_SLIDE_BACKWARD_KEYS = ["r"]
      SEARCH_SLIDE_FORWARD_NEXT_KEYS  = ["s"]
      SEARCH_SLIDE_BACKWARD_NEXT_KEYS = ["r"]
      STOP_SLIDE_SEARCH_KEYS = ["g"]
    end

    module Alt
      RESET_ADJUSTMENT_KEYS = ["a"]
      RESET_TIMER_KEYS      = ["t"]
    end

    module ShiftControlAlt
      TOGGLE_TERMINAL_KEYS = ["t"]
    end
  end
end

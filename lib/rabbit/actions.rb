module Rabbit
  class Action
    attr_reader :name

    def initialize(name, enabled_proc: nil, activate_proc: nil)
      @name = name
      @enabled_proc = enabled_proc
      @activate_proc = activate_proc
    end

    def enabled?
      @enabled_proc ? @enabled_proc.call : true
    end

    def activate(parameter = nil)
      @activate_proc&.call(self, parameter)
    end

    def update; end

    # Stub for Gio-based callers
    def change_state(value); end
  end

  class Actions
    include GetText

    attr_reader :group

    def initialize(canvas)
      @canvas = canvas
      @actions = {}
      @group = nil

      build_move_actions
      build_output_actions
      build_window_actions
      build_theme_actions
      build_view_actions
      build_graffiti_actions
      build_content_actions
      build_hole_actions
      build_search_actions
      build_log_level_actions
      build_quit_actions
    end

    def update_status
      # no-op in Slint version
    end

    def find_action(name)
      @actions[name]
    end

    def [](name)
      @actions[name]
    end

    private

    def guard
      yield
    rescue Exception
      Rabbit.logger.warn($!)
    end

    def build_action(name, update_enabled: nil, **_opts)
      activate_proc = lambda do |action, parameter|
        guard { yield(action, parameter) }
      end
      action = Action.new(name,
                          enabled_proc: update_enabled,
                          activate_proc: activate_proc)
      @actions[name] = action
    end

    def build_move_actions
      build_action("Next",
                   update_enabled: -> { @canvas.have_next? }) do
        @canvas.move_to_next_if_can
      end
      build_action("Previous",
                   update_enabled: -> { @canvas.have_previous? }) do
        @canvas.move_to_previous_if_can
      end
      build_action("NextSlide",
                   update_enabled: -> { @canvas.have_next_slide? }) do
        @canvas.move_to_next_if_can
      end
      build_action("PreviousSlide",
                   update_enabled: -> { @canvas.have_previous_slide? }) do
        @canvas.move_to_previous_if_can
      end
      build_action("FirstSlide",
                   update_enabled: -> { !@canvas.first_slide? }) do
        @canvas.move_to_first
      end
      build_action("LastSlide",
                   update_enabled: -> { !@canvas.last_slide? }) do
        @canvas.move_to_last
      end
      build_action("JumpToSlide") do |_action, index|
        @canvas.move_to_if_can(index.to_i)
      end
      build_action("JumpToRelativeSlide") do |_action, index|
        @canvas.move_to_if_can(@canvas.current_index + index.to_i)
      end
    end

    def build_output_actions
      build_action("SaveAsImage",
                   update_enabled: -> { !@canvas.processing? }) do
        @canvas.save_as_image
      end
      build_action("Print",
                   update_enabled: -> { !@canvas.processing? }) do
        @canvas.print
      end
    end

    def build_window_actions
      build_action("Iconify") do
        @canvas.iconify
      end
      build_action("ToggleFullscreen",
                   update_enabled: -> { !@canvas.applying? }) do
        @canvas.toggle_fullscreen
      end
    end

    def build_theme_actions
      build_action("ChangeTheme",
                   update_enabled: -> { !@canvas.applying? }) do |_action, name|
        @canvas.apply_theme(name.to_s)
      end
      build_action("MergeTheme",
                   update_enabled: -> { !@canvas.applying? }) do |_action, name|
        @canvas.merge_theme(name.to_s)
      end
      build_action("ReloadTheme",
                   update_enabled: -> { !@canvas.applying? }) do
        @canvas.reload_theme
      end
    end

    def build_view_actions
      build_action("Redraw") do
        @canvas.redraw
      end
      build_action("CacheAllSlides",
                   update_enabled: -> { !@canvas.processing? }) do
        @canvas.cache_all_slides
      end
      build_action("ResetAdjustment") do
        @canvas.rest_adjustment
      end
      build_action("ResetTimer") do
        @canvas.reset_timer
      end
      build_action("ToggleSpotlight") do |action|
        @canvas.toggle_spotlight
        action.update
      end
      build_action("ToggleMagnifier") do |action|
        @canvas.toggle_magnifier
        action.update
      end
    end

    def build_graffiti_actions
      build_action("ToggleGraffitiMode") do |action|
        @canvas.toggle_graffiti_mode
        action.update
      end
      build_action("ClearGraffiti") do
        @canvas.clear_graffiti
      end
      build_action("UndoGraffiti") do
        @canvas.undo_graffiti
      end
      build_action("ChangeGraffitiColor") do
        @canvas.change_graffiti_color
      end
    end

    def build_content_actions
      build_action("ClearSlide") do
        @canvas.clear_slide
      end
      build_action("ToggleIndexMode",
                   update_enabled: -> { !@canvas.processing? }) do |action|
        @canvas.toggle_index_mode
        action.update
      end
      build_action("ToggleInfoWindow") do |action|
        @canvas.toggle_info_window
        action.update
      end
      build_action("ToggleTerminal") do
        @canvas.toggle_terminal
      end
      build_action("ChangeBlankMode") do |action, parameter|
        mode = parameter.to_s
        case mode
        when "show"
          @canvas.toggle_whiteout if @canvas.whiteouting?
          @canvas.toggle_blackout if @canvas.blackouting?
        when "whiteout"
          @canvas.toggle_whiteout
        when "blackout"
          @canvas.toggle_blackout
        end
      end
      build_action("ToggleWhiteout") do
        if @canvas.whiteouting?
          self["ChangeBlankMode"]&.activate("show")
        else
          self["ChangeBlankMode"]&.activate("whiteout")
        end
      end
      build_action("ToggleBlackout") do
        if @canvas.blackouting?
          self["ChangeBlankMode"]&.activate("show")
        else
          self["ChangeBlankMode"]&.activate("blackout")
        end
      end
    end

    def build_hole_actions
      build_action("ExpandHole") { @canvas.expand_hole }
      build_action("NarrowHole") { @canvas.narrow_hole }
    end

    def build_search_actions
      build_action("SearchSlideForward",
                   update_enabled: -> { !@canvas.searching? }) do
        @canvas.search_slide(true)
        update_status
      end
      build_action("SearchSlideBackward",
                   update_enabled: -> { !@canvas.searching? }) do
        @canvas.search_slide(false)
        update_status
      end
      build_action("SearchSlideForwardNext",
                   update_enabled: -> { @canvas.searching? }) do
        @canvas.search_slide(true)
        update_status
      end
      build_action("SearchSlideBackwardNext",
                   update_enabled: -> { @canvas.searching? }) do
        @canvas.search_slide(false)
        update_status
      end
      build_action("StopSlideSearch",
                   update_enabled: -> { @canvas.searching? }) do
        @canvas.stop_search_slide
        update_status
      end
    end

    def build_log_level_actions
      build_action("ChangeLogLevel") do |_action, parameter|
        Rabbit.logger.level = Logger::Severity.level(parameter.to_s)
      end
    end

    def build_quit_actions
      build_action("Quit") do
        if !@canvas.processing? or
           @canvas.confirm(_("Now processing... Do you really quit?"))
          @canvas.quit
        end
      end
    end
  end
end

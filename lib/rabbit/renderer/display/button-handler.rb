module Rabbit
  module Renderer
    module Display
      module ButtonHandler
        BUTTON_PRESS_ACCEPTING_TIME = 0.250

        ButtonPressEvent = Struct.new(:button, :n_presses, :x, :y, :state) do
          def event_type
            :button_press
          end
        end

        ButtonReleaseEvent = Struct.new(:button, :n_presses, :x, :y, :state) do
          def event_type
            :button_release
          end
        end

        ModifierState = Struct.new(:shift, :ctrl, :alt) do
          def control_mask?; ctrl; end
          def alt_mask?; alt; end
          def shift_mask?; shift; end
          def to_i; 0; end
        end

        def initialize(*args, &block)
          super
          init_button_handler
        end

        def handle_slint_pointer_pressed(x, y, button)
          state = ModifierState.new(false, false, false)
          @last_button_press_event = ButtonPressEvent.new(button, 1, x, y, state)
          call_hook_procs(@button_press_hook_procs, @last_button_press_event)
        end

        def handle_slint_pointer_released(x, y, button)
          return unless @last_button_press_event

          state = ModifierState.new(false, false, false)
          release_event = ButtonReleaseEvent.new(button, 1, x, y, state)

          handled = call_hook_procs(@button_release_hook_procs,
                                    release_event,
                                    @last_button_press_event)
          unless handled
            button_type = button_number_to_type(button)
            if button_type
              handler = "handle_button_#{button_type}_single_click"
              if respond_to?(handler, true)
                __send__(handler, @last_button_press_event, release_event)
                start_button_handler
              end
            end
          end
        end

        private

        def init_button_handler
          @button_handling = false
          @last_button_press_event = nil
          @_button_timer = nil
          @_button_timer2 = nil
          clear_button_handler
        end

        def clear_button_handler
          @button_handler = []
        end

        def set_button_event(widget)
          # wired via Frame callbacks
        end

        def button_number_to_type(button)
          case button
          when 1 then "primary"
          when 2 then "middle"
          when 3 then "secondary"
          else nil
          end
        end

        def handle_button_primary_single_click(event, release_event)
          if release_event.state.control_mask?
            add_button_handler do
              toggle_menu(release_event.x, release_event.y)
              true
            end
          elsif !release_event.state.alt_mask?
            add_button_handler do
              popdown_menu
              @canvas.activate("NextSlide")
              true
            end
          end
        end

        def handle_button_middle_single_click(event, release_event)
          unless release_event.state.alt_mask?
            add_button_handler do
              popdown_menu
              @canvas.activate("PreviousSlide")
              true
            end
          end
        end

        def handle_button_secondary_single_click(event, release_event)
          add_button_handler do
            toggle_menu(release_event.x, release_event.y)
            true
          end
        end

        def add_button_handler(handler=nil, &block)
          handler ||= Proc.new(&block)
          @button_handler.push(handler)
        end

        def call_button_handler
          $stderr.puts "CALL_BTN: #{@button_handler.size} handlers"
          until @button_handler.empty?
            result = @button_handler.pop.call
            $stderr.puts "CALL_BTN: result=#{result}"
            clear_button_handler if result
          end
        end

        def start_button_handler
          if @button_handling
            @button_event_coming = true
          else
            @button_handling = true
            @button_event_coming = false
            @_button_timer = ::Slint::Timer.new
            @_button_timer.start_single_shot(BUTTON_PRESS_ACCEPTING_TIME, proc {
              if @button_event_coming
                @_button_timer2 = ::Slint::Timer.new
                @_button_timer2.start_single_shot(BUTTON_PRESS_ACCEPTING_TIME, proc {
                  call_button_handler
                  @button_handling = false
                })
              else
                call_button_handler
                @button_handling = false
              end
            })
          end
        end
      end
    end
  end
end

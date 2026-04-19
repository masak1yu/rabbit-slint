module Rabbit
  module CursorManager
    def init_cursor_manager; end
    def keep_cursor(name); end
    def restore_cursor(name); end
    def update_cursor(cursor, force = false); end
  end
end

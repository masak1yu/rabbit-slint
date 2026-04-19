# Copyright (C) 2012-2025  Sutou Kouhei <kou@cozmixng.org>
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along
# with this program; if not, write to the Free Software Foundation, Inc.,
# 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.

require_relative "gettext"

module Rabbit
  class GemFinder
    include GetText

    def find(name, prefix)
      normalized_name = name.downcase
      unless normalized_name.start_with?(prefix)
        normalized_name = "#{prefix}#{normalized_name}"
      end

      spec = nil
      begin
        spec = Gem::Specification.find_by_name(name)
      rescue Gem::LoadError
        begin
          spec = Gem::Specification.find_by_name(normalized_name)
        rescue Gem::LoadError
          # Gem not installed; skip automatic installation in Slint version
        end
      end
      spec
    end
  end
end

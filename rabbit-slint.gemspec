# Copyright (C) 2025  Rabbit Slint Contributors
#
# This program is free software; you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation; either version 2 of the License, or
# (at your option) any later version.

require_relative "lib/rabbit/version"

Gem::Specification.new do |spec|
  spec.name = "rabbit-slint"
  spec.version = Rabbit::VERSION.dup
  spec.homepage = "https://github.com/masak1yu/rabbit-slint"
  spec.authors = ["Kouhei Sutou", "masak1yu"]
  spec.email = ["kou@cozmixng.org", "ucdmsky@gmail.com"]
  spec.summary = "Rabbit is a presentation tool for Rubyist (Slint version)"
  normalize_new_lines = lambda do |text|
    paragraphs = text.split("\n\n").collect do |paragraph|
      paragraph.gsub("\n", "")
    end
    paragraphs.join("\n\n")
  end
  spec.description = normalize_new_lines.call(<<-DESCRIPTION)
You can create your slide as a text file. It means that you can version control
your slide like your Ruby scripts. You can custom your slide style by Ruby.
So Rabbit is for Rubyist.

You can use RD, Markdown and Wiki format as slide source.

Rabbit provides programmer friendly keyboard interface. It uses Emacs and Vi
style keybindings by default.

This is the Slint version of Rabbit, using ruby-slint for the GUI layer.
  DESCRIPTION
  spec.license = "GPL-2.0-or-later"

  spec.files = ["Rakefile", "COPYING", "GPL", "README.md", "Gemfile"]
  spec.files += ["#{spec.name}.gemspec"]
  spec.files += Dir.glob("lib/**/*.rb")
  spec.files += Dir.glob("ui/**/*.slint")
  spec.files.reject! { |file| !File.file?(file) }
  Dir.chdir("bin") do
    spec.executables = Dir.glob("*")
  end

  spec.required_ruby_version = ">= 2.4.0"

  spec.add_runtime_dependency("coderay", ">= 1.0.0")
  spec.add_runtime_dependency("csv")
  spec.add_runtime_dependency("drb")
  spec.add_runtime_dependency("gdk_pixbuf2", ">= 3.0.9")
  spec.add_runtime_dependency("gettext", ">= 3.0.1")
  spec.add_runtime_dependency("hikidoc")
  spec.add_runtime_dependency("kramdown-parser-gfm")
  spec.add_runtime_dependency("nokogiri")
  spec.add_runtime_dependency("ostruct")
  spec.add_runtime_dependency("poppler", ">= 3.2.5")
  spec.add_runtime_dependency("rdtool")
  spec.add_runtime_dependency("rouge")
  spec.add_runtime_dependency("rsvg2", ">= 3.1.4")
  spec.add_runtime_dependency("rttool")
  spec.add_runtime_dependency("cairo")
  spec.add_runtime_dependency("pango")
end

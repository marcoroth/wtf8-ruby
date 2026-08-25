# frozen_string_literal: true

require_relative "lib/wtf8/version"

Gem::Specification.new do |spec|
  spec.name = "wtf8"
  spec.version = WTF8::VERSION
  spec.authors = ["Marco Roth"]
  spec.email = ["marco.roth@intergga.ch"]

  spec.summary = "Ruby Implementation of the WTF-8 encoding."
  spec.description = "A superset of UTF-8 that encodes surrogate code points if they are not in a pair, for representing potentially ill-formed UTF-16 from systems such as JavaScript and Windows. Also handles CESU-8 and Java's Modified UTF-8."
  spec.homepage = "https://github.com/marcoroth/wtf8-ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"
  spec.require_paths = ["lib"]

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/marcoroth/wtf8-ruby"
  spec.metadata["changelog_uri"] = "https://github.com/marcoroth/wtf8-ruby/releases"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir[
    "wtf8.gemspec",
    "LICENSE.txt",
    "README.md",
    "lib/**/*.rb",
    "sig/**/*.rbs"
  ]
end

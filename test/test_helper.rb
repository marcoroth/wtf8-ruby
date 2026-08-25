# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "wtf8"
require "maxitest/autorun"
require "minitest/spec"

Minitest::Spec::DSL.send(:alias_method, :test, :it)
Minitest::Spec::DSL.send(:alias_method, :xtest, :xit)

LEAD_SURROGATE = 0xD83D
TRAIL_SURROGATE = 0xDE00
GRINNING_FACE = 0x1F600

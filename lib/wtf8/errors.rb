# frozen_string_literal: true

module WTF8
  class Error < StandardError; end
  class InvalidByteSequenceError < Error; end
  class InvalidCodePointError < Error; end
end

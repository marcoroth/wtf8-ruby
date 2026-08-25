# frozen_string_literal: true

require "test_helper"

module WTF8
  class ErrorsTest < Minitest::Spec
    test "says which pair it found written the long way" do
      error = assert_raises(WTF8::InvalidByteSequenceError) { WTF8.from_wtf8("\xED\xA0\xBD\xED\xB8\x80") }

      assert_equal "U+D83D U+DE00 is an encoded surrogate pair, which WTF-8 writes as one four-byte sequence", error.message
    end

    test "says which code point was out of range" do
      error = assert_raises(WTF8::InvalidCodePointError) { WTF8.from_wtf8("\xF5\x80\x80\x80") }

      assert_equal "U+140000 is above U+10FFFF", error.message
    end

    test "says what it was handed instead of a code point" do
      error = assert_raises(WTF8::InvalidCodePointError) { WTF8.from_code_points([0x61, "b"]) }

      assert_equal '"b" is not a code point in U+0000..U+10FFFF', error.message
    end

    test "points at from_utf16 when handed a pair to encode" do
      error = assert_raises(WTF8::InvalidCodePointError) do
        WTF8.from_code_points([LEAD_SURROGATE, TRAIL_SURROGATE])
      end

      assert_equal "a surrogate pair has to be combined before it is encoded, which from_utf16 does", error.message
    end

    test "passes on what Ruby said about bytes Ruby already rejects" do
      error = assert_raises(WTF8::InvalidByteSequenceError) { WTF8.from_wtf8("\xC0\x80") }

      assert_equal "redundant UTF-8 sequence", error.message
    end

    test "every error it raises is an error" do
      assert_operator WTF8::InvalidByteSequenceError, :<, WTF8::Error
      assert_operator WTF8::InvalidCodePointError, :<, WTF8::Error
      assert_operator WTF8::Error, :<, StandardError
    end
  end
end

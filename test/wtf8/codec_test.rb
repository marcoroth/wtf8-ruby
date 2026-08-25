# frozen_string_literal: true

require "test_helper"

module WTF8
  class CodecTest < Minitest::Spec
    test "encodes a surrogate the way UTF-8 encodes anything else" do
      assert_equal [0xED, 0xA0, 0x80], Codec.encode([0xD800]).bytes
      assert_equal [0xED, 0xBF, 0xBF], Codec.encode([0xDFFF]).bytes
    end

    test "encodes everything else exactly as UTF-8 does" do
      assert_equal "héllo 😀".b, Codec.encode("héllo 😀".codepoints)
    end

    test "answers binary bytes, since they are not UTF-8 and should not claim to be" do
      assert_equal Encoding::BINARY, Codec.encode([0xD800]).encoding
    end

    test "reads back what it wrote" do
      code_points = [0x41, 0xD800, GRINNING_FACE, 0xDFFF, 0x7E]

      assert_equal code_points, Codec.decode(Codec.encode(code_points))
    end

    test "refuses a surrogate pair written as two three-byte sequences" do
      refute Codec.valid?("\xED\xA0\xBD\xED\xB8\x80")
    end

    test "accepts the same pair written as one four-byte sequence" do
      assert Codec.valid?("\xF0\x9F\x98\x80")
      assert_equal [GRINNING_FACE], Codec.decode("\xF0\x9F\x98\x80")
    end

    test "refuses an overlong sequence" do
      refute Codec.valid?("\xC0\x80")
      refute Codec.valid?("\xE0\x80\xAF")
    end

    test "refuses a truncated sequence" do
      refute Codec.valid?("\xED")
      refute Codec.valid?("\xED\xA0")
    end

    test "refuses a continuation byte with nothing to continue" do
      refute Codec.valid?("\x80")
    end

    test "refuses what is above U+10FFFF, which Ruby's own unpack does not" do
      assert_equal [0x140000], "\xF5\x80\x80\x80".b.unpack("U*")

      refute Codec.valid?("\xF5\x80\x80\x80")
    end

    test "refuses the five-byte sequences UTF-8 had before 2003" do
      refute Codec.valid?("\xF8\x88\x80\x80\x80")
    end

    test "refuses a code point outside Unicode when encoding" do
      assert_raises(WTF8::InvalidCodePointError) { Codec.encode([0x110000]) }
      assert_raises(WTF8::InvalidCodePointError) { Codec.encode([-1]) }
    end

    test "calls a string with no surrogates well formed" do
      assert Codec.well_formed?(Codec.from_utf8("héllo 😀"))
    end

    test "calls a string with one not well formed, though it is still valid WTF-8" do
      assert Codec.valid?("\xED\xA0\x80")
      refute Codec.well_formed?("\xED\xA0\x80")
    end

    test "refuses to read bytes that are not UTF-8 as UTF-8" do
      assert_raises(WTF8::InvalidByteSequenceError) { Codec.from_utf8("\xED\xA0\x80".dup.force_encoding("UTF-8")) }
    end
  end
end

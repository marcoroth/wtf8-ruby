# frozen_string_literal: true

require "test_helper"

class WTF8Test < Minitest::Spec
  test "has a version number" do
    assert_equal "0.1.0", WTF8::VERSION
  end

  test "reads UTF-8, which is WTF-8 already" do
    assert_equal [0x68, 0x69, GRINNING_FACE], WTF8.from_utf8("hi😀").code_points
  end

  test "reads UTF-16 code units" do
    assert_equal [GRINNING_FACE], WTF8.from_utf16([LEAD_SURROGATE, TRAIL_SURROGATE]).code_points
  end

  test "reads bytes that are WTF-8 already" do
    assert_equal [0xD800], WTF8.from_wtf8("\xED\xA0\x80").code_points
  end

  test "reads code points, surrogates included" do
    assert_equal [0x61, 0xD800], WTF8.from_code_points([0x61, 0xD800]).code_points
  end

  test "says a lone surrogate is valid WTF-8" do
    assert WTF8.valid?("\xED\xA0\x80")
  end

  test "says a surrogate pair written as two sequences is not" do
    refute WTF8.valid?("\xED\xA0\xBD\xED\xB8\x80")
  end
end

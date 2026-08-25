# frozen_string_literal: true

require "test_helper"

module WTF8
  class StringTest < Minitest::Spec
    let(:left) { WTF8.from_code_points([0x61, LEAD_SURROGATE]) }
    let(:right) { WTF8.from_code_points([TRAIL_SURROGATE, 0x62]) }
    let(:emoji) { WTF8.from_utf8("a😀b") }

    test "counts a surrogate as one code point" do
      assert_equal 2, left.length
      assert_equal 2, left.size
    end

    test "where Ruby, reading the same bytes as UTF-8, counts three" do
      assert_equal 4, left.raw.dup.force_encoding("UTF-8").length
    end

    test "counts bytes as bytes" do
      assert_equal 4, left.bytesize
    end

    test "iterates the code points Ruby raises on" do
      assert_raises(ArgumentError) { left.raw.dup.force_encoding("UTF-8").codepoints }

      assert_equal [0x61, LEAD_SURROGATE], left.each_code_point.to_a
    end

    test "joins so that a split pair goes back together" do
      assert_equal [0x61, GRINNING_FACE, 0x62], (left + right).code_points
      assert_equal 3, (left + right).length
    end

    test "joins with an ordinary Ruby string too" do
      assert_equal "hi😀", (WTF8.from_utf8("hi") + "😀").to_s
    end

    test "answers UTF-8 for anything that will fit in it" do
      assert_equal "a😀b", (left + right).to_s
    end

    test "and a replacement character for anything that will not" do
      assert_equal "a\u{FFFD}", left.to_s
      assert_equal "a?", left.to_utf8(replacement: "?")
    end

    test "knows whether it is UTF-8 as well as WTF-8" do
      refute_predicate left, :well_formed?
      assert_predicate emoji, :well_formed?
    end

    test "shows a surrogate as the escape that would produce it" do
      assert_equal %(#<WTF8::String "a\\u{D83D}">), left.inspect
    end

    test "compares and hashes by its bytes, however it was built" do
      assert_equal WTF8.from_utf8("😀"), WTF8.from_utf16([LEAD_SURROGATE, TRAIL_SURROGATE])
      assert_equal 1, { WTF8.from_utf8("😀") => 1 }[WTF8.from_utf16([LEAD_SURROGATE, TRAIL_SURROGATE])]
    end

    test "does not equal a Ruby string that happens to hold the same bytes" do
      refute_equal WTF8.from_utf8("hi"), "hi"
    end

    test "sorts" do
      assert_equal ["a", "b", "c"], [WTF8.from_utf8("c"), WTF8.from_utf8("a"), WTF8.from_utf8("b")].sort.map(&:to_s)
    end

    test "is frozen, bytes and all" do
      assert_predicate left, :frozen?
      assert_predicate left.raw, :frozen?
    end

    test "checks what it is built from" do
      assert_raises(WTF8::InvalidByteSequenceError) { WTF8.from_wtf8("\xED\xA0\xBD\xED\xB8\x80") }
    end

    test "slices by code point" do
      assert_equal "a", emoji[0].to_s
      assert_equal "😀", emoji[1].to_s
      assert_equal "a😀", emoji[0..1].to_s
      assert_nil emoji[9]
    end

    test "tells what it starts and ends with" do
      assert emoji.start_with?("a")
      assert emoji.end_with?("b")
      assert left.start_with?(WTF8.from_utf8("a"))
      refute left.end_with?("b")
    end

    test "knows when it is empty" do
      assert_predicate WTF8.from_utf8(""), :empty?
      refute_predicate emoji, :empty?
    end
  end

  class SliceUTF16Test < Minitest::Spec
    let(:emoji) { WTF8.from_utf8("a😀b") }

    test "is three code points and four code units" do
      assert_equal 3, emoji.length
      assert_equal 4, emoji.to_utf16.length
    end

    test "cutting a supplementary code point in half answers a lone surrogate" do
      assert_equal [0x61, LEAD_SURROGATE], emoji.slice_utf16(0..1).code_points
      assert_equal [TRAIL_SURROGATE, 0x62], emoji.slice_utf16(2..3).code_points
    end

    test "and the halves join back into what they were cut from" do
      assert_equal emoji, emoji.slice_utf16(0..1) + emoji.slice_utf16(2..3)
    end

    test "so the halves are longer apart than together" do
      halves = [emoji.slice_utf16(0..1), emoji.slice_utf16(2..3)]

      assert_equal 4, halves.sum(&:length)
      assert_equal 3, (halves[0] + halves[1]).length
    end
  end
end

# frozen_string_literal: true

require "test_helper"

module WTF8
  class ConcatTest < Minitest::Spec
    let(:left) { Codec.encode([0x61, LEAD_SURROGATE]) }
    let(:right) { Codec.encode([TRAIL_SURROGATE, 0x62]) }

    test "joining the bytes and nothing else would produce something ill-formed" do
      refute Codec.valid?(left + right)
    end

    test "joining them properly puts the split pair back together" do
      assert_equal [0x61, GRINNING_FACE, 0x62], Codec.decode(Codec.concat(left, right))
    end

    test "the pair comes out as the one four-byte sequence it should be" do
      assert_equal [0x61, 0xF0, 0x9F, 0x98, 0x80, 0x62], Codec.concat(left, right).bytes
    end

    test "so two strings of two code points join into one of three" do
      assert_equal 2, Codec.decode(left).length
      assert_equal 2, Codec.decode(right).length
      assert_equal 3, Codec.decode(Codec.concat(left, right)).length
    end

    test "leaves a lead followed by a lead alone" do
      joined = Codec.concat(Codec.encode([LEAD_SURROGATE]), Codec.encode([LEAD_SURROGATE]))

      assert_equal [LEAD_SURROGATE, LEAD_SURROGATE], Codec.decode(joined)
    end

    test "leaves a trail followed by a trail alone" do
      joined = Codec.concat(Codec.encode([TRAIL_SURROGATE]), Codec.encode([TRAIL_SURROGATE]))

      assert_equal [TRAIL_SURROGATE, TRAIL_SURROGATE], Codec.decode(joined)
    end

    test "leaves a trail followed by a lead alone, which is a pair only backwards" do
      joined = Codec.concat(Codec.encode([TRAIL_SURROGATE]), Codec.encode([LEAD_SURROGATE]))

      assert_equal [TRAIL_SURROGATE, LEAD_SURROGATE], Codec.decode(joined)
    end

    test "joins ordinary text the ordinary way" do
      assert_equal "abcd".b, Codec.concat(Codec.from_utf8("ab"), Codec.from_utf8("cd"))
    end

    test "joins with nothing" do
      assert_equal left, Codec.concat(left, "")
      assert_equal right, Codec.concat("", right)
      assert_equal "".b, Codec.concat("", "")
    end

    test "does not mistake the tail of a four-byte sequence for a lead" do
      emoji = Codec.from_utf8("😀")

      assert_equal [GRINNING_FACE, TRAIL_SURROGATE], Codec.decode(Codec.concat(emoji, right.byteslice(0, 3)))
    end
  end
end

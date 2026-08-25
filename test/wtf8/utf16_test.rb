# frozen_string_literal: true

require "test_helper"

module WTF8
  class UTF16Test < Minitest::Spec
    UNIT_SEQUENCES = [
      [],
      [0x41],
      [0x41, 0xD800],
      [0xDC00, 0x41],
      [LEAD_SURROGATE, TRAIL_SURROGATE],
      [LEAD_SURROGATE, LEAD_SURROGATE, TRAIL_SURROGATE],
      [TRAIL_SURROGATE, LEAD_SURROGATE],
      [0xD800, 0xD800],
      [0xDFFF, 0xDBFF],
      [0xFFFF, 0x0000, 0xD800]
    ].freeze

    UNIT_SEQUENCES.each do |units|
      shown = units.map { |unit| format("%04X", unit) }.join(" ")

      test "reads back #{shown.empty? ? "nothing" : shown} as what it was" do
        assert_equal units, Codec.to_utf16(Codec.from_utf16(units))
      end
    end

    test "pairs the surrogates that pair" do
      assert_equal [GRINNING_FACE], Codec.decode(Codec.from_utf16([LEAD_SURROGATE, TRAIL_SURROGATE]))
    end

    test "keeps a trail followed by a lead as two surrogates, being a pair only backwards" do
      units = [TRAIL_SURROGATE, LEAD_SURROGATE]

      assert_equal units, Codec.decode(Codec.from_utf16(units))
    end

    test "keeps a lead that never found its trail" do
      assert_equal [0xD800], Codec.decode(Codec.from_utf16([0xD800]))
    end

    test "refuses what is not a code unit" do
      assert_raises(WTF8::InvalidCodePointError) { Codec.from_utf16([0x10000]) }
    end

    test "agrees with Ruby byte for byte on anything Ruby will encode" do
      assert_equal "héllo 😀".encode("UTF-16LE").b, Codec.to_utf16le(Codec.from_utf8("héllo 😀"))
      assert_equal "héllo 😀".encode("UTF-16BE").b, Codec.to_utf16be(Codec.from_utf8("héllo 😀"))
    end

    test "reads what Ruby refuses to read" do
      lone = [0xD800].pack("v")

      assert_raises(Encoding::InvalidByteSequenceError) { lone.dup.force_encoding("UTF-16LE").encode("UTF-8") }

      assert_equal [0xD800], Codec.decode(Codec.from_utf16le(lone))
    end

    test "reads big endian too" do
      assert_equal [0xD800], Codec.decode(Codec.from_utf16be([0xD800].pack("n")))
    end
  end
end

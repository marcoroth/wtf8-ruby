# frozen_string_literal: true

require "test_helper"

module WTF8
  class UTF8Test < Minitest::Spec
    let(:with_lone_surrogate) { Codec.encode([0x61, 0xD800, 0x62]) }

    test "spends one replacement character on a surrogate" do
      assert_equal "a\u{FFFD}b", Codec.to_utf8(with_lone_surrogate)
    end

    test "where Ruby, reading the same bytes as broken UTF-8, spends three" do
      assert_equal "???", "\xED\xA0\x80".dup.force_encoding("UTF-8").scrub("?")
      assert_equal "a?b", Codec.to_utf8(with_lone_surrogate, replacement: "?")
    end

    test "can be told to spend nothing" do
      assert_equal "ab", Codec.to_utf8(with_lone_surrogate, replacement: "")
    end

    test "answers something Ruby is willing to call UTF-8" do
      converted = Codec.to_utf8(with_lone_surrogate)

      assert_equal Encoding::UTF_8, converted.encoding
      assert_predicate converted, :valid_encoding?
    end

    test "leaves a string with no surrogates exactly as it was" do
      assert_equal "héllo 😀", Codec.to_utf8(Codec.from_utf8("héllo 😀"))
    end

    test "keeps a supplementary code point, which is not a surrogate once it is encoded" do
      assert_equal "😀", Codec.to_utf8(Codec.from_utf16([LEAD_SURROGATE, TRAIL_SURROGATE]))
    end
  end
end

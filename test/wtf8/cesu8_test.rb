# frozen_string_literal: true

require "test_helper"

module WTF8
  class CESU8Test < Minitest::Spec
    test "agrees with Ruby's own transcoder byte for byte" do
      assert_equal "héllo 😀".encode("CESU-8").b, CESU8.encode(Codec.from_utf8("héllo 😀"))
    end

    test "and reads back what Ruby's own transcoder wrote" do
      assert_equal "héllo 😀", Codec.to_utf8(CESU8.decode("héllo 😀".encode("CESU-8").b))
    end

    test "writes a supplementary code point as its two surrogates, where WTF-8 refuses to" do
      assert_equal [0xED, 0xA0, 0xBD, 0xED, 0xB8, 0x80], CESU8.encode(Codec.from_utf8("😀")).bytes
      assert_equal [0xF0, 0x9F, 0x98, 0x80], Codec.from_utf8("😀").bytes
    end

    test "reads a lone surrogate, which Ruby's own transcoder refuses in both directions" do
      assert_raises(Encoding::InvalidByteSequenceError) { [0xD800].pack("U").encode("CESU-8") }
      assert_raises(Encoding::InvalidByteSequenceError) { "\xED\xA0\x80".dup.force_encoding("CESU-8").encode("UTF-8") }

      assert_equal [0xD800], Codec.decode(CESU8.decode("\xED\xA0\x80"))
      assert_equal [0xED, 0xA0, 0x80], CESU8.encode(Codec.encode([0xD800])).bytes
    end

    test "refuses a four-byte sequence, which is not CESU-8 at all" do
      assert_raises(WTF8::InvalidByteSequenceError) { CESU8.decode(Codec.from_utf8("😀")) }
    end

    test "unless told to read the mixture anyway" do
      assert_equal [GRINNING_FACE], Codec.decode(CESU8.decode(Codec.from_utf8("😀"), strict: false))
    end

    test "reads back everything it writes" do
      wtf8 = Codec.encode([0x00, 0x61, 0xD800, GRINNING_FACE, 0xDFFF])

      assert_equal wtf8, CESU8.decode(CESU8.encode(wtf8))
    end
  end

  class ModifiedUTF8Test < Minitest::Spec
    test "writes U+0000 as C0 80 so that no NUL byte appears" do
      assert_equal [0x61, 0xC0, 0x80, 0x62], ModifiedUTF8.encode(Codec.encode([0x61, 0x00, 0x62])).bytes
    end

    test "which is an overlong sequence, and so illegal in real UTF-8" do
      refute_predicate "\xC0\x80".dup.force_encoding("UTF-8"), :valid_encoding?
    end

    test "and writes a supplementary code point the way CESU-8 does" do
      assert_equal CESU8.encode(Codec.from_utf8("😀")), ModifiedUTF8.encode(Codec.from_utf8("😀"))
    end

    test "reads back everything it writes" do
      wtf8 = Codec.encode([0x00, 0x61, 0xD800, GRINNING_FACE])

      assert_equal wtf8, ModifiedUTF8.decode(ModifiedUTF8.encode(wtf8))
    end
  end
end

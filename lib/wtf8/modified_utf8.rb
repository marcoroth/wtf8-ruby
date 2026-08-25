# frozen_string_literal: true

module WTF8
  module ModifiedUTF8
    NUL = "\x00"
    ENCODED_NUL = "\xC0\x80"

    #: (::String) -> ::String
    def self.encode(bytes)
      CESU8.encode(bytes).gsub(NUL.b, ENCODED_NUL.b)
    end

    #: (::String, ?strict: bool) -> ::String
    def self.decode(bytes, strict: true)
      CESU8.decode(bytes.b.gsub(ENCODED_NUL.b, NUL.b), strict: strict)
    end
  end
end

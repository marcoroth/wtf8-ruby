# frozen_string_literal: true

module WTF8
  module CESU8
    #: (::String) -> ::String
    def self.encode(bytes)
      cesu8 = +"".b

      Codec.decode(bytes).each do |code_point|
        if code_point > 0xFFFF
          Surrogates.split(code_point).each { |unit| cesu8 << [unit].pack("U").b }
        else
          cesu8 << [code_point].pack("U").b
        end
      end

      cesu8
    end

    #: (::String, ?strict: bool) -> ::String
    def self.decode(bytes, strict: true)
      code_points = Codec.unpack(bytes)

      wtf8 = +"".b
      index = 0

      while index < code_points.length
        code_point = code_points[index]
        following = code_points[index + 1]

        if code_point > Codec::MAX_CODE_POINT
          raise InvalidCodePointError, format("U+%04X is above U+10FFFF", code_point)
        elsif code_point > 0xFFFF
          raise InvalidByteSequenceError, "a four-byte sequence is not CESU-8" if strict

          wtf8 << [code_point].pack("U").b
          index += 1
        elsif Surrogates.lead?(code_point) && following && Surrogates.trail?(following)
          wtf8 << [Surrogates.combine(code_point, following)].pack("U").b
          index += 2
        else
          wtf8 << [code_point].pack("U").b
          index += 1
        end
      end

      wtf8
    end
  end
end

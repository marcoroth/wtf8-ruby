# frozen_string_literal: true

module WTF8
  module Codec
    MAX_CODE_POINT = 0x10FFFF
    REPLACEMENT_CHARACTER = "\u{FFFD}"

    #: (::String) -> Array[Integer]
    def self.decode(bytes)
      code_points = unpack(bytes)

      code_points.each do |code_point|
        next unless code_point > MAX_CODE_POINT

        raise InvalidCodePointError, format("U+%04X is above U+10FFFF", code_point)
      end

      code_points.each_cons(2) do |pair|
        lead = pair[0]
        trail = pair[1]

        next unless Surrogates.lead?(lead) && Surrogates.trail?(trail)

        raise InvalidByteSequenceError, format("U+%<lead>04X U+%<trail>04X is an encoded surrogate pair, which WTF-8 writes as one four-byte sequence", lead: lead, trail: trail)
      end

      code_points
    end

    #: (::String) -> Array[Integer]
    def self.unpack(bytes)
      bytes.b.unpack("U*") #: Array[Integer]
    rescue ArgumentError => e
      raise InvalidByteSequenceError, e.message
    end

    #: (Array[Integer]) -> ::String
    def self.encode(code_points)
      code_points.each do |code_point|
        next if code_point.is_a?(Integer) && code_point >= 0 && code_point <= MAX_CODE_POINT

        raise InvalidCodePointError, "#{code_point.inspect} is not a code point in U+0000..U+10FFFF"
      end

      code_points.each_cons(2) do |pair|
        next unless Surrogates.lead?(pair[0]) && Surrogates.trail?(pair[1])

        raise InvalidCodePointError, "a surrogate pair has to be combined before it is encoded, which from_utf16 does"
      end

      code_points.each_with_object(+"".b) { |code_point, bytes| bytes << [code_point].pack("U").b }
    end

    #: (::String) -> bool
    def self.valid?(bytes)
      decode(bytes)
      true
    rescue Error
      false
    end

    #: (::String) -> bool
    def self.well_formed?(bytes)
      bytes.b.dup.force_encoding(Encoding::UTF_8).valid_encoding?
    end

    #: (::String) -> ::String
    def self.from_utf8(string)
      string = string.encode(Encoding::UTF_8) unless string.encoding == Encoding::UTF_8 || string.ascii_only?

      raise InvalidByteSequenceError, "not valid UTF-8" unless string.valid_encoding?

      string.b
    end

    #: (::String, ?replacement: ::String) -> ::String
    def self.to_utf8(bytes, replacement: REPLACEMENT_CHARACTER)
      utf8 = +""

      decode(bytes).each do |code_point|
        utf8 << (Surrogates.surrogate?(code_point) ? replacement : [code_point].pack("U"))
      end

      utf8.force_encoding(Encoding::UTF_8)
    end

    #: (Array[Integer]) -> ::String
    def self.from_utf16(units)
      bytes = +"".b
      index = 0

      while index < units.length
        unit = units[index]

        unless unit.is_a?(Integer) && unit >= 0 && unit <= 0xFFFF
          raise InvalidCodePointError, "#{unit.inspect} is not a UTF-16 code unit"
        end

        following = units[index + 1]

        if Surrogates.lead?(unit) && following && Surrogates.trail?(following)
          bytes << [Surrogates.combine(unit, following)].pack("U").b
          index += 2
        else
          bytes << [unit].pack("U").b
          index += 1
        end
      end

      bytes
    end

    #: (::String) -> Array[Integer]
    def self.to_utf16(bytes)
      decode(bytes).flat_map { |code_point| code_point > 0xFFFF ? Surrogates.split(code_point) : code_point }
    end

    #: (::String) -> ::String
    def self.from_utf16le(bytes)
      units = bytes.b.unpack("v*") #: Array[Integer]

      from_utf16(units)
    end

    #: (::String) -> ::String
    def self.from_utf16be(bytes)
      units = bytes.b.unpack("n*") #: Array[Integer]

      from_utf16(units)
    end

    #: (::String) -> ::String
    def self.to_utf16le(bytes)
      to_utf16(bytes).pack("v*")
    end

    #: (::String) -> ::String
    def self.to_utf16be(bytes)
      to_utf16(bytes).pack("n*")
    end

    #: (::String, ::String) -> ::String
    def self.concat(left, right)
      left = left.b
      right = right.b

      return left + right unless ends_with_lead_surrogate?(left) && starts_with_trail_surrogate?(right)

      lead_bytes = left.byteslice(-3, 3) #: ::String
      trail_bytes = right.byteslice(0, 3) #: ::String
      head = left.byteslice(0, left.bytesize - 3) #: ::String
      tail = right.byteslice(3, right.bytesize - 3) #: ::String

      lead = lead_bytes.unpack1("U") #: Integer
      trail = trail_bytes.unpack1("U") #: Integer

      head + [Surrogates.combine(lead, trail)].pack("U").b + tail
    end

    #: (::String) -> bool
    def self.ends_with_lead_surrogate?(bytes)
      bytes.bytesize >= 3 && bytes.getbyte(-3) == Surrogates::PREFIX_BYTE && Surrogates::LEAD_SECOND_BYTE.cover?(bytes.getbyte(-2))
    end

    #: (::String) -> bool
    def self.starts_with_trail_surrogate?(bytes)
      bytes.bytesize >= 3 && bytes.getbyte(0) == Surrogates::PREFIX_BYTE && Surrogates::TRAIL_SECOND_BYTE.cover?(bytes.getbyte(1))
    end
  end
end

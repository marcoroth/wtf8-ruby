# frozen_string_literal: true

module WTF8
  module Surrogates
    RANGE = 0xD800..0xDFFF
    LEAD_RANGE = 0xD800..0xDBFF
    TRAIL_RANGE = 0xDC00..0xDFFF

    PREFIX_BYTE = 0xED
    LEAD_SECOND_BYTE = 0xA0..0xAF
    TRAIL_SECOND_BYTE = 0xB0..0xBF

    #: (Integer) -> bool
    def self.surrogate?(code_point)
      RANGE.cover?(code_point)
    end

    #: (Integer) -> bool
    def self.lead?(code_point)
      LEAD_RANGE.cover?(code_point)
    end

    #: (Integer) -> bool
    def self.trail?(code_point)
      TRAIL_RANGE.cover?(code_point)
    end

    #: (Integer, Integer) -> Integer
    def self.combine(lead, trail)
      0x10000 + ((lead - 0xD800) << 10) + (trail - 0xDC00)
    end

    #: (Integer) -> Array[Integer]
    def self.split(code_point)
      remainder = code_point - 0x10000

      [0xD800 + (remainder >> 10), 0xDC00 + (remainder & 0x3FF)]
    end
  end
end

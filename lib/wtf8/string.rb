# frozen_string_literal: true

module WTF8
  class String
    include Comparable

    #: (::String) -> WTF8::String
    def self.from_utf8(string) = new(Codec.from_utf8(string))

    #: (Array[Integer]) -> WTF8::String
    def self.from_utf16(units) = new(Codec.from_utf16(units))

    #: (::String) -> WTF8::String
    def self.from_utf16le(bytes) = new(Codec.from_utf16le(bytes))

    #: (::String) -> WTF8::String
    def self.from_utf16be(bytes) = new(Codec.from_utf16be(bytes))

    #: (Array[Integer]) -> WTF8::String
    def self.from_code_points(code_points) = new(Codec.encode(code_points))

    #: (::String, ?strict: bool) -> WTF8::String
    def self.from_cesu8(bytes, strict: true) = new(CESU8.decode(bytes, strict: strict))

    #: (::String, ?strict: bool) -> WTF8::String
    def self.from_modified_utf8(bytes, strict: true) = new(ModifiedUTF8.decode(bytes, strict: strict))

    attr_reader :raw #: ::String
    attr_reader :code_points #: Array[Integer]

    #: (::String) -> void
    def initialize(bytes)
      @raw = bytes.b.freeze
      @code_points = Codec.decode(@raw).freeze

      freeze
    end

    #: () -> Integer
    def length = code_points.length

    alias size length

    #: () -> Integer
    def bytesize = @raw.bytesize

    #: () -> bool
    def empty? = @raw.empty?

    #: () -> bool
    def well_formed? = Codec.well_formed?(@raw)

    #: () { (Integer) -> void } -> WTF8::String
    #: () -> Enumerator[Integer, WTF8::String]
    def each_code_point(&block)
      return enum_for(:each_code_point) unless block

      code_points.each(&block)

      self
    end

    #: (WTF8::String | ::String) -> WTF8::String
    def +(other)
      self.class.new(Codec.concat(@raw, other.is_a?(WTF8::String) ? other.raw : Codec.from_utf8(other)))
    end

    #: (Integer) -> WTF8::String?
    #: (Range[Integer]) -> WTF8::String?
    def [](index)
      case index
      when Range
        sliced = code_points[index]

        sliced && self.class.from_code_points(sliced)
      else
        code_point = code_points[index]

        code_point && self.class.from_code_points([code_point])
      end
    end

    alias slice []

    #: (Range[Integer]) -> WTF8::String
    def slice_utf16(range)
      self.class.from_utf16(to_utf16[range] || [])
    end

    #: (WTF8::String | ::String) -> bool
    def start_with?(prefix)
      @raw.start_with?(prefix.is_a?(WTF8::String) ? prefix.raw : Codec.from_utf8(prefix))
    end

    #: (WTF8::String | ::String) -> bool
    def end_with?(suffix)
      @raw.end_with?(suffix.is_a?(WTF8::String) ? suffix.raw : Codec.from_utf8(suffix))
    end

    #: (?replacement: ::String) -> ::String
    def to_utf8(replacement: Codec::REPLACEMENT_CHARACTER) = Codec.to_utf8(@raw, replacement: replacement)

    alias to_s to_utf8

    #: () -> Array[Integer]
    def to_utf16 = Codec.to_utf16(@raw)

    #: () -> ::String
    def to_utf16le = Codec.to_utf16le(@raw)

    #: () -> ::String
    def to_utf16be = Codec.to_utf16be(@raw)

    #: () -> ::String
    def to_cesu8 = CESU8.encode(@raw)

    #: () -> ::String
    def to_modified_utf8 = ModifiedUTF8.encode(@raw)

    #: (untyped) -> bool
    def ==(other)
      other.is_a?(WTF8::String) && other.raw == @raw
    end

    alias eql? ==

    #: () -> Integer
    def hash = [self.class, @raw].hash

    #: (untyped) -> Integer?
    def <=>(other)
      other.is_a?(WTF8::String) ? (@raw <=> other.raw) : nil
    end

    #: () -> ::String
    def inspect
      shown = code_points.map { |code_point|
        if Surrogates.surrogate?(code_point)
          format("\\u{%04X}", code_point)
        else
          [code_point].pack("U").inspect[1..-2]
        end
      }.join

      %(#<#{self.class.name} "#{shown}">)
    end
  end
end

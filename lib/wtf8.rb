# frozen_string_literal: true

require_relative "wtf8/version"
require_relative "wtf8/errors"
require_relative "wtf8/surrogates"
require_relative "wtf8/codec"
require_relative "wtf8/cesu8"
require_relative "wtf8/modified_utf8"
require_relative "wtf8/string"

module WTF8
  #: (::String) -> WTF8::String
  def self.from_utf8(string) = String.from_utf8(string)

  #: (Array[Integer]) -> WTF8::String
  def self.from_utf16(units) = String.from_utf16(units)

  #: (::String) -> WTF8::String
  def self.from_utf16le(bytes) = String.from_utf16le(bytes)

  #: (::String) -> WTF8::String
  def self.from_utf16be(bytes) = String.from_utf16be(bytes)

  #: (Array[Integer]) -> WTF8::String
  def self.from_code_points(code_points) = String.from_code_points(code_points)

  #: (::String, ?strict: bool) -> WTF8::String
  def self.from_cesu8(bytes, strict: true) = String.from_cesu8(bytes, strict: strict)

  #: (::String, ?strict: bool) -> WTF8::String
  def self.from_modified_utf8(bytes, strict: true) = String.from_modified_utf8(bytes, strict: strict)

  #: (::String) -> WTF8::String
  def self.from_wtf8(bytes) = String.new(bytes)

  #: (::String) -> bool
  def self.valid?(bytes) = Codec.valid?(bytes)
end

# frozen_string_literal: true

module Battleship
  class Ship
    attr_reader :coordinates, :hits

    def initialize(coordinates)
      @coordinates = coordinates.freeze
      @hits = []
    end

    def size
      @coordinates.length
    end

    def covers?(coord)
      @coordinates.include?(coord)
    end

    def register_hit(coord)
      return false unless covers?(coord)
      return false if @hits.include?(coord)

      @hits << coord
      true
    end

    def sunk?
      @hits.length == @coordinates.length
    end
  end
end

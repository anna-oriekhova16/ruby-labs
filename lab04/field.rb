# frozen_string_literal: true

require_relative 'config'
require_relative 'errors'
require_relative 'ship'

module Battleship
  class Field
    attr_reader :ships, :shots

    def initialize(rng: Random.new)
      @size = Config::BOARD_SIZE
      @rng = rng
      @grid = Array.new(@size) { Array.new(@size, Config::SYMBOLS[:water]) }
      @ships = []
      @shots = {}
    end

    def self.parse_coordinate(input)
      token = input.to_s.strip.upcase
      unless token.match?(/\A[A-J](?:10|[1-9])\z/)
        raise Errors::InvalidCoordinateError, "Некоректна координата '#{input}'. Очікується формат A1..J10."
      end

      col = Config::COLUMNS.index(token[0])
      row = token[1..].to_i - 1
      [row, col]
    end

    def self.format_coordinate(coord)
      row, col = coord
      "#{Config::COLUMNS[col]}#{row + 1}"
    end

    def place_fleet_randomly!
      Config::FLEET_SIZES.each do |ship_len|
        placed = place_single_ship_randomly(ship_len)
        raise Errors::PlacementError, "Не вдалося розмістити корабель довжиною #{ship_len}." unless placed
      end
    end

    def receive_shot(coord)
      row, col = coord
      unless in_bounds?(row, col)
        raise Errors::InvalidCoordinateError, 'Координата поза межами поля 10×10.'
      end

      if @shots.key?(coord)
        raise Errors::DuplicateShotError, "Постріл у клітинку #{self.class.format_coordinate(coord)} вже виконувався."
      end

      target = @ships.find { |ship| ship.covers?(coord) }
      if target.nil?
        @shots[coord] = :miss
        @grid[row][col] = Config::SYMBOLS[:miss]
        return :miss
      end

      target.register_hit(coord)
      if target.sunk?
        mark_sunk(target)
        :sunk
      else
        @shots[coord] = :hit
        @grid[row][col] = Config::SYMBOLS[:hit]
        :hit
      end
    end

    def all_sunk?
      @ships.all?(&:sunk?)
    end

    def display_rows(reveal_ships:)
      lines = ['   ' + Config::COLUMNS.map { |ch| " #{ch}" }.join]
      @size.times do |r|
        cells = @size.times.map do |c|
          symbol = @grid[r][c]
          symbol = Config::SYMBOLS[:water] if !reveal_ships && symbol == Config::SYMBOLS[:ship]
          " #{symbol}"
        end
        lines << format('%2d %s', r + 1, cells.join)
      end
      lines
    end

    def unshot_coordinates
      coords = []
      @size.times do |r|
        @size.times do |c|
          coord = [r, c]
          coords << coord unless @shots.key?(coord)
        end
      end
      coords
    end

    private

    def place_single_ship_randomly(length)
      500.times do
        horizontal = @rng.rand(2).zero?
        row = @rng.rand(@size)
        col = @rng.rand(@size)
        coords = build_coordinates(row, col, length, horizontal)
        next unless can_place?(coords)

        coords.each { |r, c| @grid[r][c] = Config::SYMBOLS[:ship] }
        @ships << Ship.new(coords)
        return true
      end
      false
    end

    def build_coordinates(row, col, length, horizontal)
      Array.new(length) do |offset|
        horizontal ? [row, col + offset] : [row + offset, col]
      end
    end

    def can_place?(coords)
      coords.all? do |row, col|
        in_bounds?(row, col) && surrounding_cells_clear?(row, col)
      end
    end

    def surrounding_cells_clear?(row, col)
      ((row - 1)..(row + 1)).each do |r|
        ((col - 1)..(col + 1)).each do |c|
          next unless in_bounds?(r, c)
          return false if @grid[r][c] == Config::SYMBOLS[:ship]
        end
      end
      true
    end

    def in_bounds?(row, col)
      row >= 0 && row < @size && col >= 0 && col < @size
    end

    def mark_sunk(ship)
      ship.coordinates.each do |r, c|
        @shots[[r, c]] = :sunk
        @grid[r][c] = Config::SYMBOLS[:sunk]
      end
    end
  end
end

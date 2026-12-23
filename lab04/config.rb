# frozen_string_literal: true

module Battleship
  module Config
    BOARD_SIZE = 10
    COLUMNS = ('A'..'J').to_a.freeze
    FLEET_SIZES = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1].freeze

    SYMBOLS = {
      water: '~',
      ship: 'O',
      miss: '*',
      hit: 'X',
      sunk: '#'
    }.freeze
  end
end

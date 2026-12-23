# frozen_string_literal: true

module Battleship
  module Errors
    class GameError < StandardError; end
    class InvalidCoordinateError < GameError; end
    class DuplicateShotError < GameError; end
    class PlacementError < GameError; end
  end
end

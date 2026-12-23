# frozen_string_literal: true

module Battleship
  class Scoreboard
    attr_reader :wins, :losses

    def initialize
      @wins = 0
      @losses = 0
    end

    def record_win
      @wins += 1
    end

    def record_loss
      @losses += 1
    end

    def total_games
      @wins + @losses
    end

    def summary
      "Зіграно ігор: #{total_games} | Перемог: #{@wins} | Поразок: #{@losses}"
    end
  end
end

# frozen_string_literal: true

require_relative 'config'
require_relative 'errors'
require_relative 'field'
require_relative 'scoreboard'

module Battleship
  class Match
    def initialize(scoreboard:, input: $stdin, output: $stdout, rng: Random.new)
      @scoreboard = scoreboard
      @input = input
      @output = output
      @rng = rng
      @player_field = Field.new(rng: @rng)
      @computer_field = Field.new(rng: @rng)
      @player_field.place_fleet_randomly!
      @computer_field.place_fleet_randomly!
    end

    def run
      @output.puts "\n=== Нова гра «Морський бій» ==="
      @output.puts 'Введіть координату пострілу (A1..J10) або 0 для повернення в меню.'

      loop do
        render_fields(reveal_enemy: false)

        turn_result = player_turn
        return :aborted if turn_result == :aborted

        if @computer_field.all_sunk?
          finish_game(player_won: true)
          return :win
        end

        computer_turn
        if @player_field.all_sunk?
          finish_game(player_won: false)
          return :loss
        end
      end
    end

    private

    def player_turn
      loop do
        @output.print "\nВаш постріл (A1..J10, 0 - меню): "
        raw = @input.gets
        return :aborted if raw.nil?

        token = raw.strip
        return :aborted if token == '0'

        begin
          coord = Field.parse_coordinate(token)
          outcome = @computer_field.receive_shot(coord)
          @output.puts "Ваш результат (#{Field.format_coordinate(coord)}): #{outcome_label(outcome)}"
          return :done
        rescue Errors::GameError => e
          @output.puts "Помилка: #{e.message}"
        end
      end
    end

    def computer_turn
      candidates = @player_field.unshot_coordinates
      return if candidates.empty?

      coord = candidates[@rng.rand(candidates.length)]
      outcome = @player_field.receive_shot(coord)
      @output.puts "Хід комп'ютера (#{Field.format_coordinate(coord)}): #{outcome_label(outcome)}"
    end

    def outcome_label(outcome)
      case outcome
      when :miss then 'Мимо'
      when :hit then 'Влучання!'
      when :sunk then 'Корабель знищено!'
      else outcome.to_s
      end
    end

    def finish_game(player_won:)
      render_fields(reveal_enemy: true)
      if player_won
        @scoreboard.record_win
        @output.puts "\nПеремога! Усі кораблі суперника знищено."
      else
        @scoreboard.record_loss
        @output.puts "\nПоразка. Комп'ютер знищив весь ваш флот."
      end
    end

    def render_fields(reveal_enemy:)
      left = @player_field.display_rows(reveal_ships: true)
      right = @computer_field.display_rows(reveal_ships: reveal_enemy)

      @output.puts
      @output.puts format('%-26s    %s', 'ВАШЕ ПОЛЕ', reveal_enemy ? "ПОЛЕ КОМП'ЮТЕРА (ВІДКРИТО)" : "ПОЛЕ КОМП'ЮТЕРА")
      left.zip(right).each do |l_row, r_row|
        @output.puts "#{l_row}      #{r_row}"
      end
      @output.puts 'Символи: ~ вода, O корабель, * мимо, X влучання, # знищено'
    end
  end

  class Application
    def initialize(input: $stdin, output: $stdout)
      @input = input
      @output = output
      @scoreboard = Scoreboard.new
    end

    def start
      loop do
        print_menu
        choice = @input.gets&.strip
        break if choice.nil? || choice == '4'

        case choice
        when '1'
          Match.new(scoreboard: @scoreboard, input: @input, output: @output).run
        when '2'
          print_rules
        when '3'
          @output.puts "\n#{@scoreboard.summary}"
        else
          @output.puts 'Оберіть пункт меню від 1 до 4.'
        end
      end
      @output.puts 'До побачення!'
    end

    private

    def print_menu
      @output.puts "\n=== МОРСЬКИЙ БІЙ ==="
      @output.puts '1 - Нова гра'
      @output.puts '2 - Правила'
      @output.puts '3 - Статистика'
      @output.puts '4 - Вихід'
      @output.print 'Ваш вибір: '
    end

    def print_rules
      @output.puts "\n--- Правила гри ---"
      @output.puts 'Поле 10×10, флот кожного гравця: 1×4, 2×3, 3×2, 4×1.'
      @output.puts 'Кораблі не торкаються один одного навіть по діагоналі.'
      @output.puts 'Постріли виконуються по черзі у форматі A1..J10. Повторні постріли заборонені.'
      @output.puts 'Перемагає той, хто першим знищить увесь флот суперника.'
    end
  end
end

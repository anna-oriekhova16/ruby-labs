# frozen_string_literal: true

CHOICES = {
  '1' => :rock,
  '2' => :scissors,
  '3' => :paper,
  'камінь' => :rock,
  'ножиці' => :scissors,
  'папір' => :paper
}.freeze

CHOICE_LABELS = {
  rock: 'Камінь',
  scissors: 'Ножиці',
  paper: 'Папір'
}.freeze

WIN_MAP = {
  rock: :scissors,
  scissors: :paper,
  paper: :rock
}.freeze

def decide_winner(player_choice, computer_choice)
  return :draw if player_choice == computer_choice

  WIN_MAP[player_choice] == computer_choice ? :player : :computer
end

def outcome_message(result)
  case result
  when :player then 'Ви перемогли!'
  when :computer then "Комп'ютер переміг!"
  else 'Нічия!'
  end
end

def print_scoreboard(stats, output)
  output.puts "--- Статистика (раундів: #{stats[:rounds]}) ---"
  output.puts "Ваші перемоги: #{stats[:player]} | Перемоги комп'ютера: #{stats[:computer]} | Нічиї: #{stats[:draws]}"
  output.puts
end

def play_rps(input: $stdin, output: $stdout, rng: Random.new)
  stats = { rounds: 0, player: 0, computer: 0, draws: 0 }
  available = CHOICE_LABELS.keys

  output.puts '=== Гра «Камінь, ножиці, папір» ==='
  output.puts 'Оберіть: 1 - камінь, 2 - ножиці, 3 - папір (0 - вихід)'
  output.puts

  loop do
    output.print 'Ваш хід: '
    raw = input.gets
    break if raw.nil?

    token = raw.strip.downcase
    break if %w[0 exit вихід q].include?(token)

    player_choice = CHOICES[token]
    if player_choice.nil?
      output.puts 'Некоректний вибір. Введіть 1 (камінь), 2 (ножиці), 3 (папір) або 0 для виходу.'
      next
    end

    computer_choice = available[rng.rand(available.length)]
    result = decide_winner(player_choice, computer_choice)

    stats[:rounds] += 1
    case result
    when :player then stats[:player] += 1
    when :computer then stats[:computer] += 1
    else stats[:draws] += 1
    end

    output.puts "Ви: #{CHOICE_LABELS[player_choice]} | Комп'ютер: #{CHOICE_LABELS[computer_choice]}"
    output.puts outcome_message(result)
    print_scoreboard(stats, output)
  end

  output.puts 'Гру завершено. Дякуємо за участь!'
  stats
end

play_rps if $PROGRAM_NAME == __FILE__

# frozen_string_literal: true

def parse_guess(raw)
  cleaned = raw.to_s.strip
  return nil unless cleaned.match?(/\A\d+\z/)

  value = cleaned.to_i
  (1..100).include?(value) ? value : nil
end

def play_game(secret: rand(1..100), input: $stdin, output: $stdout)
  attempts = 0
  output.puts '=== Гра «Вгадай число» ==='
  output.puts 'Загадано ціле число від 1 до 100. Спробуйте його вгадати!'

  loop do
    output.print 'Ваш варіант: '
    line = input.gets
    if line.nil?
      output.puts "\nГру завершено достроково."
      return { guessed: false, attempts: attempts, secret: secret }
    end

    guess = parse_guess(line)
    if guess.nil?
      output.puts 'Будь ласка, введіть ціле число в діапазоні від 1 до 100.'
      next
    end

    attempts += 1

    if guess < secret
      output.puts 'Більше!'
    elsif guess > secret
      output.puts 'Менше!'
    else
      output.puts "Вгадано! Загадане число: #{secret}. Кількість спроб: #{attempts}."
      return { guessed: true, attempts: attempts, secret: secret }
    end
  end
end

play_game if $PROGRAM_NAME == __FILE__

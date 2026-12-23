# frozen_string_literal: true

def word_stats(text)
  tokens = text.to_s.scan(/[\p{L}\p{N}'-]+/)
  return { count: 0, longest: nil, unique_count: 0 } if tokens.empty?

  longest_word = tokens.max_by(&:length)
  unique_words = tokens.map(&:downcase).uniq

  {
    count: tokens.length,
    longest: longest_word,
    unique_count: unique_words.length
  }
end

def run_word_stats_cli
  puts '=== Статистика слів у тексті ==='
  print 'Введіть рядок тексту: '
  input = $stdin.gets
  return if input.nil?

  result = word_stats(input.chomp)
  puts
  puts "Кількість слів: #{result[:count]}"
  puts "Найдовше слово: #{result[:longest] || '(відсутнє)'}"
  puts "Унікальних слів (без урахування регістру): #{result[:unique_count]}"
end

run_word_stats_cli if $PROGRAM_NAME == __FILE__

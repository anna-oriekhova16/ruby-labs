# frozen_string_literal: true

PUZZLES_4X4 = {
  easy: [
    [1, 0, 0, 4],
    [0, 4, 1, 0],
    [0, 1, 4, 0],
    [4, 0, 0, 1]
  ],
  medium: [
    [2, 0, 0, 3],
    [0, 1, 4, 0],
    [0, 3, 2, 0],
    [1, 0, 0, 4]
  ],
  hard: [
    [0, 0, 3, 0],
    [0, 4, 0, 0],
    [0, 0, 1, 0],
    [2, 0, 0, 0]
  ]
}.freeze

PUZZLE_9X9 = [
  [5, 3, 0, 0, 7, 0, 0, 0, 0],
  [6, 0, 0, 1, 9, 5, 0, 0, 0],
  [0, 9, 8, 0, 0, 0, 0, 6, 0],
  [8, 0, 0, 0, 6, 0, 0, 0, 3],
  [4, 0, 0, 8, 0, 3, 0, 0, 1],
  [7, 0, 0, 0, 2, 0, 0, 0, 6],
  [0, 6, 0, 0, 0, 0, 2, 8, 0],
  [0, 0, 0, 4, 1, 9, 0, 0, 5],
  [0, 0, 0, 0, 8, 0, 0, 7, 9]
].freeze

SOLUTION_9X9 = [
  [5, 3, 4, 6, 7, 8, 9, 1, 2],
  [6, 7, 2, 1, 9, 5, 3, 4, 8],
  [1, 9, 8, 3, 4, 2, 5, 6, 7],
  [8, 5, 9, 7, 6, 1, 4, 2, 3],
  [4, 2, 6, 8, 5, 3, 7, 9, 1],
  [7, 1, 3, 9, 2, 4, 8, 5, 6],
  [9, 6, 1, 5, 3, 7, 2, 8, 4],
  [2, 8, 7, 4, 1, 9, 6, 3, 5],
  [3, 4, 5, 2, 8, 6, 1, 7, 9]
].freeze

def deep_copy(grid)
  grid.map(&:dup)
end

def box_size_for(size)
  size == 4 ? 2 : 3
end

def valid_placement?(grid, row, col, num)
  size = grid.length
  box = box_size_for(size)

  return false if grid[row].include?(num)
  return false if grid.any? { |r| r[col] == num }

  start_r = (row / box) * box
  start_c = (col / box) * box

  (start_r...(start_r + box)).each do |r|
    (start_c...(start_c + box)).each do |c|
      return false if grid[r][c] == num
    end
  end

  true
end

def solve_sudoku(grid)
  size = grid.length
  size.times do |r|
    size.times do |c|
      next unless grid[r][c].zero?

      (1..size).each do |num|
        next unless valid_placement?(grid, r, c, num)

        grid[r][c] = num
        return true if solve_sudoku(grid)

        grid[r][c] = 0
      end
      return false
    end
  end
  true
end

def board_complete?(grid)
  size = grid.length
  size.times do |r|
    size.times do |c|
      value = grid[r][c]
      return false unless (1..size).include?(value)

      grid[r][c] = 0
      valid = valid_placement?(grid, r, c, value)
      grid[r][c] = value
      return false unless valid
    end
  end
  true
end

def render_board(grid, fixed)
  size = grid.length
  box = box_size_for(size)
  header = (1..size).map { |c| c.to_s.center(3) }.join
  sep_unit = '-' * (box * 3)
  h_line = '   +' + Array.new(box, sep_unit).join('+') + '+'

  puts
  puts "    #{header}"
  size.times do |r|
    puts h_line if (r % box).zero?
    line = format('%2d |', r + 1)
    size.times do |c|
      val = grid[r][c]
      cell = val.zero? ? '.' : val.to_s
      cell = "[#{cell}]" if fixed[r][c] && !val.zero?
      line += cell.center(3)
      line += '|' if ((c + 1) % box).zero?
    end
    puts line
  end
  puts h_line
  puts 'Позначення: [число] - початкова фіксована клітинка, "." - порожня клітинка.'
end

def find_hint(grid, solution)
  size = grid.length
  size.times do |r|
    size.times do |c|
      return [r, c, solution[r][c]] if grid[r][c].zero?
    end
  end
  nil
end

def choose_board(input: $stdin, output: $stdout)
  output.puts 'Оберіть розмір поля:'
  output.puts '1 - Судоку 4×4'
  output.puts '2 - Судоку 9×9'
  output.print 'Ваш вибір: '
  choice = input.gets&.strip

  if choice == '2'
    puzzle = deep_copy(PUZZLE_9X9)
    solution = deep_copy(SOLUTION_9X9)
    return [puzzle, solution]
  end

  output.puts 'Оберіть складність для 4×4:'
  output.puts '1 - Легкий'
  output.puts '2 - Середній'
  output.puts '3 - Складний'
  output.print 'Ваш вибір: '
  diff = case input.gets&.strip
         when '2' then :medium
         when '3' then :hard
         else :easy
         end

  puzzle = deep_copy(PUZZLES_4X4[diff])
  solution = deep_copy(puzzle)
  solve_sudoku(solution)
  [puzzle, solution]
end

def run_sudoku(input: $stdin, output: $stdout)
  output.puts '=== Консольна гра «Судоку» ==='
  grid, solution = choose_board(input: input, output: output)
  size = grid.length
  fixed = grid.map { |row| row.map { |cell| !cell.zero? } }
  history = []
  moves = 0
  errors = 0
  hints_used = 0

  loop do
    render_board(grid, fixed)
    output.puts "Ходів: #{moves} | Помилок: #{errors} | Підказок використано: #{hints_used}"
    output.puts 'Команди: "рядок стовпець число" (наприклад, 1 2 3), u - скасувати хід, h - підказка, q - вихід'
    output.print '> '
    raw = input.gets
    break if raw.nil?

    cmd = raw.strip.downcase
    break if %w[q exit вихід].include?(cmd)

    if cmd == 'u'
      if history.empty?
        output.puts 'Немає ходів для скасування.'
      else
        prev_r, prev_c, prev_val = history.pop
        grid[prev_r][prev_c] = prev_val
        output.puts "Останній хід скасовано (рядок #{prev_r + 1}, стовпець #{prev_c + 1})."
      end
      next
    end

    if cmd == 'h'
      hint = find_hint(grid, solution)
      if hint.nil?
        output.puts 'Поле вже заповнене.'
      else
        hr, hc, hv = hint
        hints_used += 1
        output.puts "Підказка: рядок #{hr + 1}, стовпець #{hc + 1} -> #{hv}"
      end
      next
    end

    parts = cmd.split
    unless parts.length == 3 && parts.all? { |p| p.match?(/\A\d+\z/) }
      errors += 1
      output.puts "Некоректне введення. Введіть три числа від 1 до #{size}."
      next
    end

    r, c, val = parts.map(&:to_i)
    unless (1..size).include?(r) && (1..size).include?(c) && (1..size).include?(val)
      errors += 1
      output.puts "Координати та число мають бути в діапазоні від 1 до #{size}."
      next
    end

    row_i = r - 1
    col_i = c - 1

    if fixed[row_i][col_i]
      errors += 1
      output.puts 'Ця клітинка є початковою і її не можна змінювати.'
      next
    end

    prev_value = grid[row_i][col_i]
    grid[row_i][col_i] = 0
    if valid_placement?(grid, row_i, col_i, val)
      grid[row_i][col_i] = val
      history << [row_i, col_i, prev_value]
      moves += 1
      if board_complete?(grid)
        render_board(grid, fixed)
        output.puts "\nВітаємо! Ви успішно розв'язали Судоку #{size}×#{size}!"
        output.puts "Підсумок - ходів: #{moves}, помилок: #{errors}, підказок: #{hints_used}."
        return :won
      end
    else
      grid[row_i][col_i] = prev_value
      errors += 1
      output.puts 'Неправильний хід: порушено правило рядка, стовпця або блоку.'
    end
  end

  output.puts 'Гру завершено. До зустрічі!'
  :exit
end

run_sudoku if $PROGRAM_NAME == __FILE__

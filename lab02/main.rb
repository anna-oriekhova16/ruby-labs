# frozen_string_literal: true

def parse_cake_grid(cake)
  return nil unless cake.is_a?(String)

  rows = cake.lines.map { |line| line.delete("\r\n") }.reject(&:empty?)
  return nil if rows.empty?

  width = rows.first.length
  return nil if width.zero?
  return nil unless rows.all? { |row| row.length == width }
  return nil unless rows.all? { |row| row.match?(/\A[.o]+\z/) }

  rows
end

def valid_cake_parameters?(rows)
  height = rows.length
  width = rows.first.length
  raisin_count = rows.sum { |row| row.count('o') }

  return false unless raisin_count > 1 && raisin_count < 10

  total_area = height * width
  (total_area % raisin_count).zero?
end

def find_next_free_cell(used)
  used.each_with_index do |row, r|
    row.each_with_index do |occupied, c|
      return [r, c] unless occupied
    end
  end
  nil
end

def rectangle_valid?(rows, used, top, left, rect_h, rect_w)
  return false if top + rect_h > rows.length || left + rect_w > rows.first.length

  raisins = 0
  (top...(top + rect_h)).each do |r|
    (left...(left + rect_w)).each do |c|
      return false if used[r][c]

      raisins += 1 if rows[r][c] == 'o'
      return false if raisins > 1
    end
  end

  raisins == 1
end

def set_rectangle(used, top, left, rect_h, rect_w, value)
  (top...(top + rect_h)).each do |r|
    (left...(left + rect_w)).each do |c|
      used[r][c] = value
    end
  end
end

def extract_piece(rows, top, left, rect_h, rect_w)
  rows[top, rect_h].map { |row| row[left, rect_w] }.join("\n")
end

def possible_dimensions(area, max_w, max_h)
  dims = []
  max_w.downto(1) do |w|
    next unless (area % w).zero?

    h = area / w
    dims << [h, w] if h <= max_h
  end
  dims
end

def backtrack_cut(rows, used, dims, remaining, pieces)
  return true if remaining.zero?

  cell = find_next_free_cell(used)
  return false if cell.nil?

  top, left = cell

  dims.each do |rect_h, rect_w|
    next unless rectangle_valid?(rows, used, top, left, rect_h, rect_w)

    set_rectangle(used, top, left, rect_h, rect_w, true)
    pieces << extract_piece(rows, top, left, rect_h, rect_w)

    return true if backtrack_cut(rows, used, dims, remaining - 1, pieces)

    pieces.pop
    set_rectangle(used, top, left, rect_h, rect_w, false)
  end

  false
end

def cut_cake(cake)
  rows = parse_cake_grid(cake)
  return [] if rows.nil?
  return [] unless valid_cake_parameters?(rows)

  height = rows.length
  width = rows.first.length
  raisin_count = rows.sum { |row| row.count('o') }
  target_area = (height * width) / raisin_count

  dims = possible_dimensions(target_area, width, height)
  used = Array.new(height) { Array.new(width, false) }
  pieces = []

  backtrack_cut(rows, used, dims, raisin_count, pieces) ? pieces : []
end

def run_cake_cli
  puts '=== Розрізання пирога з родзинками ==='
  puts 'Введіть рядки пирога (символи "." та "o"). Для завершення натисніть Enter на порожньому рядку:'

  lines = []
  while (line = $stdin.gets)
    stripped = line.chomp
    break if stripped.empty?

    lines << stripped
  end

  result = cut_cake(lines.join("\n"))
  if result.empty?
    puts 'Неможливо розрізати пиріг за заданими умовами.'
    return
  end

  puts "\nЗнайдено #{result.length} шматочків:"
  result.each_with_index do |piece, index|
    puts "--- Шматочок #{index + 1} ---"
    puts piece
  end
end

run_cake_cli if $PROGRAM_NAME == __FILE__

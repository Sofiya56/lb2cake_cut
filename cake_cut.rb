def cut_cake(cake)
  rows = cake.size
  cols = cake[0].size
  raisins = []

  cake.each_with_index do |row, i|
    row.chars.each_with_index do |ch, j|
      raisins << [i, j] if ch == 'o' || ch == 'о'
    end
  end

  n = raisins.size
  total_area = rows * cols
  piece_area = total_area / n
  raise "Не можна поділити рівно" unless total_area % n == 0

  used = Array.new(rows) { Array.new(cols, false) }

  # генеруємо всі можливі прямокутники для родзинки
  def candidates_for(ri, rj, rows, cols, piece_area, cake, used)
    rects = []
    (1..rows).each do |h|
      next unless piece_area % h == 0
      w = piece_area / h
      next if w > cols

      (ri - h + 1..ri).each do |top|
        (rj - w + 1..rj).each do |left|
          bottom = top + h - 1
          right = left + w - 1
          next if top < 0 || left < 0 || bottom >= rows || right >= cols

          # перевірка, чи прямокутник валідний
          cells = []
          raisin_count = 0
          valid = true
          (top..bottom).each do |r|
            (left..right).each do |c|
              if used[r][c]
                valid = false
                break
              end
              raisin_count += 1 if cake[r][c] == 'o' || cake[r][c] == 'о'
              cells << [r, c]
            end
            break unless valid
          end

          if valid && raisin_count == 1
            rects << [top, left, bottom, right, cells]
          end
        end
      end
    end
    rects
  end

  solutions = []

  # рекурсивний пошук
  dfs = lambda do |idx, pieces|
    if idx == n
      solutions << pieces.map(&:dup)
      return
    end

    ri, rj = raisins[idx]
    candidates_for(ri, rj, rows, cols, piece_area, cake, used).each do |top, left, bottom, right, cells|
      # позначаємо
      cells.each { |r, c| used[r][c] = true }
      piece = cake[top..bottom].map { |row| row[left..right] }

      dfs.call(idx + 1, pieces + [piece])

      # відкочуємо
      cells.each { |r, c| used[r][c] = false }
    end
  end

  dfs.call(0, [])

  raise "Немає рішення" if solutions.empty?

  # вибираємо те, де перший шматок має найбільшу ширину
  solutions.max_by { |pieces| pieces[0][0].size }
end

# === ПРИКЛАДИ ===

cake1 = [
  ".о......",
  "......о.",
  "....о...",
  "..о....."
]

cake2 = [
  ".о.о....",
  "........",
  "....о...",
  "........",
  ".....о..",
  "........"
]

[cake1, cake2].each do |cake|
  result = cut_cake(cake)
  puts "Результат:"
  result.each_with_index do |piece, i|
    puts "Шматок #{i+1}:"
    piece.each { |row| puts row }
    puts "---"
  end
end

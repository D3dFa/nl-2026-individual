def summarize(input, output)
  totals = Hash.new(0)
  File.foreach(input).with_index(1) do |line, number|
    next if line.strip.empty?
    category, amount, extra = line.split
    raise ArgumentError, "Invalid line #{number}" if category.nil? || amount.nil? || extra
    value = Integer(amount, 10)
    raise ArgumentError, "Negative amount at line #{number}" if value < 0
    totals[category] += value
  end
  lines = totals.sort.map { |category, value| "#{category}: #{value}" }
  lines << "TOTAL: #{totals.values.sum}"
  File.write(output, lines.join("\n") + "\n")
end

abort("Usage: ruby main.rb INPUT OUTPUT") unless ARGV.length == 2
begin
  summarize(ARGV[0], ARGV[1])
rescue SystemCallError, ArgumentError => error
  abort(error.message)
end

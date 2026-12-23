# frozen_string_literal: true

require_relative './file_status'

class ShortFormatter
  COLUMN_WIDTH = 8
  MAX_COLUMN_COUNT = 3

  class << self
    def format(file_statuses)
      return '' if file_statuses.empty?

      width = calc_format_width(file_statuses)
      max_row_count = file_statuses.length.ceildiv(MAX_COLUMN_COUNT)

      rows = max_row_count.times.map do |row_number|
        columns = MAX_COLUMN_COUNT.times.map do |column_number|
          index = row_number + max_row_count * column_number
          next if index >= file_statuses.length

          if column_number != MAX_COLUMN_COUNT - 1
            file_statuses[index].name.ljust(width)
          else
            file_statuses[index].name
          end
        end

        columns.join
      end

      rows.join("\n")
    end

    private

    def calc_format_width(file_statuses)
      max_name_width = file_statuses.map { |file_status| file_status.name.length }.max
      max_name_width.ceildiv(COLUMN_WIDTH) * COLUMN_WIDTH
    end
  end
end

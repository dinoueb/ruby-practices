# frozen_string_literal: true

require_relative './file_status'

class FileList
  # macOSの半年の定義は「#define	SIXMONTHS	((365 / 2) * 86400)」で、整数型なので少数切り捨てで182日
  # https://github.com/apple-oss-distributions/file_cmds/blob/main/ls/print.c
  HALF_YEAR_SECOND = 60 * 60 * 24 * 182
  SHORT_FORMAT_COLUMN_WIDTH = 8
  SHORT_FORMAT_MAX_COLUMN_COUNT = 3

  def initialize(file_statuses)
    @file_statuses = file_statuses.sort_by(&:name)
  end

  def self.build(directory_path = Dir.pwd)
    file_statuses = Dir.entries(directory_path).map do |file_name|
      file_path = File.join(directory_path, file_name)
      FileStatus.new(file_path)
    end

    FileList.new(file_statuses)
  end

  def format_long(options)
    processed_file_statuses = process_file_statuses(options)

    header = format_long_header(processed_file_statuses)
    body = format_long_body(processed_file_statuses)

    "#{header}\n#{body}"
  end

  def format_short(options)
    processed_file_statuses = process_file_statuses(options)

    format_short_body(processed_file_statuses)
  end

  private

  def process_file_statuses(options)
    filtered_file_statuses = options[:all] ? @file_statuses : @file_statuses.reject(&:hidden_file?)
    options[:reverse] ? filtered_file_statuses.reverse : filtered_file_statuses
  end

  def format_long_header(file_statuses)
    "total #{file_statuses.sum(&:block_count)}"
  end

  def format_long_body(file_statuses)
    return '' if file_statuses.empty?

    column_widths = calc_long_format_widths(file_statuses)

    rows = file_statuses.map do |file_status|
      columns = [
        file_status.entry_type + file_status.permission,
        file_status.link_count.to_s.rjust(column_widths[:link_count]),
        "#{file_status.owner_name.rjust(column_widths[:owner_name])} ",
        "#{file_status.group_name.rjust(column_widths[:group_name])} ",
        file_status.bytes.to_s.rjust(column_widths[:bytes]),
        format_long_modification_time(file_status),
        file_status.name + format_long_linked_path(file_status)
      ]

      columns.join(' ')
    end

    rows.join("\n")
  end

  def calc_long_format_widths(file_statuses)
    {
      link_count: file_statuses.map { |file_status| file_status.link_count.to_s.length }.max,
      owner_name: file_statuses.map { |file_status| file_status.owner_name.length }.max,
      group_name: file_statuses.map { |file_status| file_status.group_name.length }.max,
      bytes: file_statuses.map { |file_status| file_status.bytes.to_s.length }.max
    }
  end

  def format_long_modification_time(file_status)
    six_month_ago = Time.now - HALF_YEAR_SECOND

    if file_status.modification_time < six_month_ago
      file_status.modification_time.strftime('%_m %e  %Y')
    else
      file_status.modification_time.strftime('%_m %e %R')
    end
  end

  def format_long_linked_path(file_status)
    file_status.symbolic_link? ? " -> #{file_status.linked_path}" : ''
  end

  def format_short_body(file_statuses)
    return '' if file_statuses.empty?

    column_width = calc_short_format_width(file_statuses)
    max_row_count = file_statuses.length.ceildiv(SHORT_FORMAT_MAX_COLUMN_COUNT)

    rows = max_row_count.times.map do |row_number|
      columns = SHORT_FORMAT_MAX_COLUMN_COUNT.times.map do |column_number|
        index = row_number + max_row_count * column_number
        next if index >= file_statuses.length

        if column_number != SHORT_FORMAT_MAX_COLUMN_COUNT - 1
          file_statuses[index].name.ljust(column_width)
        else
          file_statuses[index].name
        end
      end

      columns.join
    end

    rows.join("\n")
  end

  def calc_short_format_width(file_statuses)
    max_name_width = file_statuses.map { |file_status| file_status.name.length }.max
    max_name_width.ceildiv(SHORT_FORMAT_COLUMN_WIDTH) * SHORT_FORMAT_COLUMN_WIDTH
  end
end

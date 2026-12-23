# frozen_string_literal: true

require_relative './file_status'

class LongFormatter
  # macOSの半年の定義は「#define	SIXMONTHS	((365 / 2) * 86400)」で、整数型なので小数切り捨てで182日
  # https://github.com/apple-oss-distributions/file_cmds/blob/main/ls/print.c
  HALF_YEAR_SECOND = 60 * 60 * 24 * 182

  class << self
    def format(file_statuses)
      header = "total #{file_statuses.sum(&:block_count)}"
      body = format_body(file_statuses)

      "#{header}\n#{body}"
    end

    private

    def format_body(file_statuses)
      return '' if file_statuses.empty?

      six_month_ago = Time.now - HALF_YEAR_SECOND
      widths = calc_format_widths(file_statuses)

      rows = file_statuses.map do |file_status|
        modification_time_format = file_status.modification_time < six_month_ago ? '%_m %e  %Y' : '%_m %e %R'
        formatted_linked_path = file_status.symbolic_link? ? " -> #{file_status.linked_path}" : ''

        columns = [
          file_status.entry_type + file_status.permission,
          file_status.link_count.to_s.rjust(widths[:link_count]),
          "#{file_status.owner_name.rjust(widths[:owner_name])} ",
          "#{file_status.group_name.rjust(widths[:group_name])} ",
          file_status.bytes.to_s.rjust(widths[:bytes]),
          file_status.modification_time.strftime(modification_time_format),
          file_status.name + formatted_linked_path
        ]

        columns.join(' ')
      end

      rows.join("\n")
    end

    def calc_format_widths(file_statuses)
      {
        link_count: file_statuses.map { |file_status| file_status.link_count.to_s.length }.max,
        owner_name: file_statuses.map { |file_status| file_status.owner_name.length }.max,
        group_name: file_statuses.map { |file_status| file_status.group_name.length }.max,
        bytes: file_statuses.map { |file_status| file_status.bytes.to_s.length }.max
      }
    end
  end
end

#!/usr/bin/env ruby
# frozen_string_literal: true

require 'optparse'
require_relative './short_formatter'
require_relative './long_formatter'

OPTIONS = {
  '-a' => :all,
  '-r' => :reverse,
  '-l' => :long_format
}.freeze

def main
  options = parse_params
  file_statuses = list_file_statuses(Dir.pwd, options)

  directory_content = if options[:long_format]
                        LongFormatter.format(file_statuses)
                      else
                        ShortFormatter.format(file_statuses)
                      end

  puts directory_content unless directory_content.empty?
end

def parse_params
  options = {}
  option_parser = OptionParser.new

  OPTIONS.each do |option, option_name|
    option_parser.on(option) { options[option_name] = true }
  end

  option_parser.parse(ARGV)
  options
end

def list_file_statuses(directory_path, options)
  file_statuses = Dir.entries(directory_path).map do |file_name|
    file_path = File.join(directory_path, file_name)
    FileStatus.new(file_path)
  end

  sorted_file_statuses = file_statuses.sort { |a, b| a.name.upcase <=> b.name.upcase }
  filtered_file_statuses = options[:all] ? sorted_file_statuses : sorted_file_statuses.reject(&:hidden_file?)
  options[:reverse] ? filtered_file_statuses.reverse : filtered_file_statuses
end

main

#!/usr/bin/env ruby
# frozen_string_literal: true

require 'optparse'
require_relative './file_list'

OPTIONS = {
  '-a' => :all,
  '-r' => :reverse,
  '-l' => :long_format
}.freeze

def main
  options = parse_params
  format_options = options.slice(OPTIONS['-a'], OPTIONS['-r'])
  file_list = FileList.build

  if options[:long_format]
    puts file_list.format_long(format_options)
  else
    file_list_string = file_list.format_short(format_options)
    puts file_list_string if !file_list_string.empty?
  end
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

main

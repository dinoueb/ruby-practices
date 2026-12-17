# frozen_string_literal: true

require 'etc'

class FileStatus
  TYPES = {
    'file' => '-',
    'directory' => 'd',
    'characterSpecial' => 'c',
    'blockSpecial' => 'b',
    'fifo' => 'p',
    'link' => 'l',
    'socket' => 's',
    'unknown' => 'w'
  }.freeze

  def initialize(path)
    @path = path
  end

  def name
    File.basename(@path)
  end

  def block_count
    status.blocks
  end

  def entry_type
    TYPES[status.ftype]
  end

  def permission
    parse_permission(status.mode)
  end

  def link_count
    status.nlink
  end

  def owner_name
    Etc.getpwuid(status.uid).name
  end

  def group_name
    Etc.getgrgid(status.gid).name
  end

  def bytes
    status.size
  end

  def modification_time
    status.mtime
  end

  def linked_path
    File.readlink(@path)
  end

  def symbolic_link?
    File.symlink?(@path)
  end

  def hidden_file?
    name.start_with?('.')
  end

  private

  def status
    File.lstat(@path)
  end

  def parse_permission(file_mode)
    owner = parse_permission_triplets(file_mode[6..8], file_mode[11], 's')
    group = parse_permission_triplets(file_mode[3..5], file_mode[10], 's')
    other = parse_permission_triplets(file_mode[0..2], file_mode[9], 't')

    owner + group + other
  end

  def parse_permission_triplets(triplets, special, special_symbol)
    r = triplets[2] == 1 ? 'r' : '-'
    w = triplets[1] == 1 ? 'w' : '-'
    has_special = special == 1
    x = if triplets[0] == 1
          has_special ? special_symbol.downcase : 'x'
        else
          has_special ? special_symbol.upcase : '-'
        end

    r + w + x
  end
end

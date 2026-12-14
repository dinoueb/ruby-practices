# frozen_string_literal: true

require_relative './roll'
require_relative './frame'

module BowlingObject
  class Game
    FRAME_COUNT = 10

    def initialize(frames)
      @frames = frames
    end

    def self.build(roll_mark_csv)
      rolls = roll_mark_csv.split(',').map { |roll_mark| Roll.new(roll_mark) }

      roll_index = 0
      frames = Array.new(FRAME_COUNT) do |frame_index|
        next Frame.new(rolls[roll_index..]) if frame_index == FRAME_COUNT - 1

        frame = nil
        if rolls[roll_index].strike?
          frame = Frame.new([rolls[roll_index]])
          roll_index += 1
        else
          frame = Frame.new(rolls[roll_index, 2])
          roll_index += 2
        end

        frame
      end

      Game.new(frames)
    end

    def total_score
      @frames.each_with_index.sum do |frame, index|
        next frame.pin_count if index == @frames.length - 1

        if frame.strike?
          frame.pin_count + calc_strike_bonus(@frames, index)
        elsif frame.spare?
          frame.pin_count + calc_spare_bonus(@frames, index)
        else
          frame.pin_count
        end
      end
    end

    private

    def calc_strike_bonus(frames, index)
      if frames[index + 1].strike? && (index + 1 != frames.length - 1)
        frames[index + 1].pin_count + frames[index + 2].first_roll_pin_count
      else
        frames[index + 1].first_roll_pin_count + frames[index + 1].second_roll_pin_count
      end
    end

    def calc_spare_bonus(frames, index)
      frames[index + 1].first_roll_pin_count
    end
  end
end

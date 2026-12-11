# frozen_string_literal: true

require_relative './roll'

module BowlingObject
  class Frame
    MAX_PIN_COUNT = 10

    def initialize(rolls)
      @rolls = rolls
    end

    def pin_count
      @rolls.sum(&:pin_count)
    end

    def first_roll_pin_count
      @rolls[0].pin_count
    end

    def second_roll_pin_count
      @rolls[1]&.pin_count.to_i
    end

    def roll_count
      @rolls.length
    end

    def strike?
      @rolls[0].strike?
    end

    def spare?
      !strike? && (first_roll_pin_count + second_roll_pin_count == MAX_PIN_COUNT)
    end
  end
end

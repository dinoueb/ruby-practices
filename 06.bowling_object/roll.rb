# frozen_string_literal: true

module BowlingObject
  class Roll
    STRIKE_MARK = 'X'

    def initialize(mark)
      @mark = mark
    end

    def pin_count
      if @mark == STRIKE_MARK
        10
      else
        @mark.to_i
      end
    end

    def strike?
      @mark == STRIKE_MARK
    end
  end
end

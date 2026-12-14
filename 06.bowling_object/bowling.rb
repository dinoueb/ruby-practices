#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative './game'

game = BowlingObject::Game.build(ARGV[0])
puts game.total_score

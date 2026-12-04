#!/usr/bin/env ruby

require_relative './game'

game = BowlingObject::Game.build(ARGV[0])
puts game.total_score

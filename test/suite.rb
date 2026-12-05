# frozen_string_literal: true

# Loads SimpleCov before Minitest's autorun hook so coverage includes the tests.
require_relative 'test_helper'

Dir[File.expand_path('**/*_test.rb', __dir__)].each { |file| require file }

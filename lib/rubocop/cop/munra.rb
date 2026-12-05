# frozen_string_literal: true

Dir[File.expand_path('munra/*.rb', __dir__)].sort.each { |file| require file }
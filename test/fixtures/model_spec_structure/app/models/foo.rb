# frozen_string_literal: true

class Foo < ApplicationRecord
  scope :active, -> { where(active: true) }
end

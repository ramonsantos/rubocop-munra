# frozen_string_literal: true

class Admin::User < ApplicationRecord
  scope :active, -> { where(active: true) }
end

# frozen_string_literal: true

# Require `validates` / `validates_with` before ActiveRecord callbacks.
#
# @example
#   # bad
#   class Foo < ApplicationRecord
#     before_validation :strip_name
#     validates :name, presence: true
#   end
#
#   # good
#   class Foo < ApplicationRecord
#     validates :name, presence: true
#     before_validation :strip_name
#   end
class RuboCop::Cop::Munra::ValidationsBeforeCallbacks < RuboCop::Cop::Base
  include RuboCop::Cop::Munra::ClassBodyHelper

  MSG = 'Declare `validates` / `validates_with` before ActiveRecord callbacks.'

  CALLBACK_MACROS = [
    :before_validation,
    :around_validation,
    :after_validation,
    :before_save,
    :around_save,
    :after_save,
    :before_create,
    :around_create,
    :after_create,
    :before_update,
    :around_update,
    :after_update,
    :before_destroy,
    :around_destroy,
    :after_destroy,
    :after_commit,
    :before_commit,
    :after_create_commit,
    :after_update_commit,
    :after_destroy_commit,
    :after_save_commit,
    :after_rollback,
    :after_find,
    :after_initialize,
    :after_touch
  ].freeze

  def on_class(node)
    seen_callback = false
    class_body_statements(node).each do |child|
      if callback_declaration?(child)
        seen_callback = true
      elsif validation_declaration?(child) && seen_callback
        add_offense(child)
      end
    end
  end

  private

  def validation_declaration?(node)
    return false unless node.send_type?

    [:validates, :validates_with].include?(node.method_name)
  end

  def callback_declaration?(node)
    return callback_block?(node) if node.block_type?
    return false unless node.send_type?

    CALLBACK_MACROS.include?(node.method_name)
  end

  def callback_block?(node)
    send = node.send_node
    send && CALLBACK_MACROS.include?(send.method_name)
  end
end

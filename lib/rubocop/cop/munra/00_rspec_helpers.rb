# frozen_string_literal: true

module RuboCop
  module Cop
    module Munra
      module RSpecHelpers
        EXAMPLE_GROUP_METHODS = %i[describe context].freeze
        EXAMPLE_METHODS = %i[it specify example].freeze
        LET_METHODS = %i[let let!].freeze

        private

        def example_group?(node)
          return false unless node.block_type?

          send = node.send_node
          return false unless send

          EXAMPLE_GROUP_METHODS.include?(send.method_name)
        end

        def example?(node)
          return false unless node.block_type?

          send = node.send_node
          return false unless send&.receiver.nil?

          EXAMPLE_METHODS.include?(send.method_name)
        end

        def let?(node)
          return false unless node.block_type?

          send = node.send_node
          return false unless send&.receiver.nil?

          LET_METHODS.include?(send.method_name)
        end

        def block_statement_children(node)
          body = node.body
          return [] unless body

          if body.begin_type?
            body.children
          else
            [body]
          end
        end
      end
    end
  end
end
# frozen_string_literal: true

module RuboCop
  module Cop
    module Munra
      module ClassBodyHelper
        private

        def class_body_statements(class_node)
          body = class_node.body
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
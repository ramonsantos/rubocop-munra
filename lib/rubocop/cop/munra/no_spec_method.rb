# frozen_string_literal: true

# Disallows `def` in a spec.
#
# Use `let` or a helper instead of defining a method in the spec file.
#
# @example
#   # bad
#   def helper
#   end
#
#   # bad
#   def self.helper
#   end
#
#   # good
#   let(:user) { build_user }
class RuboCop::Cop::Munra::NoSpecMethod < RuboCop::Cop::Base
  MSG = 'Do not define methods in spec files; use `let` and helpers.'

  def on_def(node)
    add_offense(node)
  end

  def on_defs(node)
    add_offense(node)
  end
end

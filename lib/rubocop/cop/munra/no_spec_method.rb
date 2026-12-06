# frozen_string_literal: true

# Disallows `def` in a spec.
#
# Use `let` or a helper instead of defining a method in the spec file.
#
# @example
#   # bad
#   RSpec.describe Foo do
#     def helper
#     end
#   end
#
#   # bad
#   RSpec.describe Foo do
#     def self.helper
#     end
#   end
#
#   # good
#   RSpec.describe Foo do
#     let(:user) { build_user }
#   end
class RuboCop::Cop::Munra::NoSpecMethod < RuboCop::Cop::Base
  MSG = 'Do not define methods in spec files; use `let` and helpers.'

  def on_def(node)
    add_offense(node)
  end

  def on_defs(node)
    add_offense(node)
  end
end

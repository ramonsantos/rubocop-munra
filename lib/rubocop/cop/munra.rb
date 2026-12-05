# frozen_string_literal: true

# Loads every file under `lib/rubocop/cop/munra/`.
#
# Opens the department namespace first so those files can use compact constant
# paths (`module RuboCop::Cop::Munra::...`). Nested form is required here:
# compact style needs the parent constants to exist already.
# `Dir[]` returns paths in alphabetical order, so shared mixins (`00_*`) are
# defined before the cops that include them. Adding a cop is a new file in
# that directory; this loader does not need an edit.

module RuboCop
  module Cop
    # Department namespace for Munra cops and shared mixins.
    module Munra
    end
  end
end

Dir[File.expand_path('munra/*.rb', __dir__)].each { |file| require file }

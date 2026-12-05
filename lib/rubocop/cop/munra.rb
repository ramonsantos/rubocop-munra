# frozen_string_literal: true

# Loads every file under `lib/rubocop/cop/munra/`.
#
# `Dir[]` returns paths in alphabetical order, so shared mixins (`00_*`) are
# defined before the cops that include them. Adding a cop is a new file in
# that directory; this loader does not need an edit.

Dir[File.expand_path('munra/*.rb', __dir__)].each { |file| require file }

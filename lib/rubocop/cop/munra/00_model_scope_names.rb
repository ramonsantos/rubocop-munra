# frozen_string_literal: true

# Resolves ActiveRecord `scope` names from the model file that matches a
# model spec path.
#
# Not a cop. Maps `spec/models/**/*_spec.rb` to `app/models/**/*.rb`,
# including nested namespaces. Comment-only `scope` lines are ignored.
module RuboCop::Cop::Munra::ModelScopeNames
  SPEC_MODELS_MARKER = '/spec/models/'

  private

  def model_scope_names
    path = model_path_for_spec
    return [] unless path && File.exist?(path)

    model_scope_names_cache[path] ||= read_model_scope_names(path)
  end

  def model_scope_names_cache
    @model_scope_names_cache ||= {}
  end

  def read_model_scope_names(path)
    File.read(path).gsub(/#.*$/, '').scan(/\bscope\s+:(\w+)\b/).flatten
  rescue Errno::EACCES, Errno::ENOENT, ArgumentError, EncodingError
    []
  end

  def model_path_for_spec
    spec_path = File.expand_path(processed_source.file_path.to_s)
    index = spec_path.index(SPEC_MODELS_MARKER)
    return unless index

    relative = spec_path[(index + SPEC_MODELS_MARKER.length)..].to_s
    return unless relative.end_with?('_spec.rb')

    model_relative = "#{relative.delete_suffix('_spec.rb')}.rb"
    project_root = spec_path[0...index]
    File.join(project_root, 'app/models', model_relative)
  end
end

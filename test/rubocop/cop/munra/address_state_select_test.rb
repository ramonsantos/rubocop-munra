# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::AddressStateSelect do
  subject { inspect_cop(cop_class, source, filename, cop_config) }

  let(:cop_class) { RuboCop::Cop::Munra::AddressStateSelect }
  let(:filename) { 'app/views/admin/schools/_form.html.erb' }
  let(:cop_config) { {} }

  context 'when address_state uses a text field' do
    let(:source) do
      <<~ERB
        <%= form.text_field :address_state %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_includes(subject.first.message, 'Do not use a text field for `:address_state`')
    end
  end

  context 'when address_state uses a telephone field' do
    let(:source) do
      <<~ERB
        <%= form.telephone_field :address_state %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_includes(subject.first.message, 'Do not use a text field for `:address_state`')
    end
  end

  context 'when address_state uses text_field_tag' do
    let(:source) do
      <<~ERB
        <%= text_field_tag :address_state %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when address_state uses telephone_field_tag' do
    let(:source) do
      <<~ERB
        <%= telephone_field_tag :address_state %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when a FormBuilder attribute hash names address_state' do
    let(:source) do
      <<~ERB
        <%= f.input attribute: :address_state %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when select lacks BrazilianState.options_for_select' do
    let(:source) do
      <<~ERB
        <%= form.select :address_state, [['PE', 'PE']] %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_includes(subject.first.message, 'BrazilianState.options_for_select')
    end
  end

  context 'when select_tag lacks BrazilianState.options_for_select' do
    let(:source) do
      <<~ERB
        <%= select_tag :address_state, options_for_select([['PE', 'PE']]) %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_includes(subject.first.message, 'BrazilianState.options_for_select')
    end
  end

  context 'when a bare select lacks BrazilianState.options_for_select' do
    let(:source) do
      <<~ERB
        <%= select :address_state, [['PE', 'PE']] %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
    end
  end

  context 'when select uses BrazilianState.options_for_select' do
    let(:source) do
      <<~ERB
        <%= form.select :address_state, BrazilianState.options_for_select %>
      ERB
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when one select is good and another lacks options' do
    let(:source) do
      <<~ERB
        <%= form.select :address_state, BrazilianState.options_for_select %>
        <%= form.select :address_state, [['PE', 'PE']] %>
      ERB
    end

    it 'registers an offense only for the bad select' do
      assert_equal(1, subject.size)
      assert_includes(subject.first.message, 'BrazilianState.options_for_select')
    end
  end

  context 'when a select appears without an ERB closer' do
    let(:source) { "<%= form.select :address_state, [['PE', 'PE']]" }

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_includes(subject.first.message, 'BrazilianState.options_for_select')
    end
  end

  context 'when the source has neither a text field nor a select for the attribute' do
    let(:source) do
      <<~ERB
        <%= form.text_field :name %>
      ERB
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when collection_select names address_state' do
    let(:source) do
      <<~ERB
        <%= form.collection_select :address_state, BrazilianState.all, :id, :name %>
      ERB
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when rich_text_field names address_state' do
    let(:source) do
      <<~ERB
        <%= form.rich_text_field :address_state %>
      ERB
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end

  context 'when Attribute and OptionsCall are overridden' do
    let(:cop_config) do
      {
        'Attribute' => 'state',
        'OptionsCall' => 'StateList.for_select'
      }
    end

    let(:source) do
      <<~ERB
        <%= form.text_field :state %>
        <%= form.select :state, [['PE', 'PE']] %>
      ERB
    end

    it 'registers offenses using the configured names' do
      assert_equal(2, subject.size)
      assert_includes(subject.first.message, 'Do not use a text field for `:state`')
      assert_includes(subject.last.message, 'StateList.for_select')
    end
  end

  context 'when an overridden Attribute select uses the configured OptionsCall' do
    let(:cop_config) do
      {
        'Attribute' => 'state',
        'OptionsCall' => 'StateList.for_select'
      }
    end

    let(:source) do
      <<~ERB
        <%= form.select :state, StateList.for_select %>
      ERB
    end

    it 'registers no offense' do
      assert_empty(subject)
    end
  end
end

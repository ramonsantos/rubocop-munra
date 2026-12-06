# frozen_string_literal: true

require 'test_helper'

describe RuboCop::Cop::Munra::AddressFieldsOrder do
  subject { inspect_cop(cop_class, source, filename, cop_config) }

  let(:cop_class) { RuboCop::Cop::Munra::AddressFieldsOrder }
  let(:cop_config) { {} }
  let(:filename) { 'app/views/admin/schools/_form.html.erb' }

  let(:expected_message) do
    'Address fields must appear in order: zip_code, state, city, district, street, number, complement.'
  end

  context 'when address fields are out of order' do
    let(:source) do
      <<~ERB
        <%= form.select :address_state, BrazilianState.options_for_select %>
        <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
        <%= render 'shared/icon_text_field', attribute: :address_city %>
      ERB
    end

    it 'registers an offense' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end

  context 'when address fields follow the configured order' do
    let(:source) do
      <<~ERB
        <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
        <%= form.select :address_state, BrazilianState.options_for_select %>
        <%= render 'shared/icon_text_field', attribute: :address_city %>
      ERB
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when fewer than two address fields appear' do
    let(:source) do
      <<~ERB
        <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
      ERB
    end

    it 'does not register an offense' do
      assert_empty(subject)
    end
  end

  context 'when the same address field appears more than once' do
    let(:source) do
      <<~ERB
        <%= render 'shared/icon_text_field', attribute: :address_city %>
        <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
        <%= render 'shared/icon_text_field', attribute: :address_city %>
      ERB
    end

    it 'registers an offense using the first occurrence of each field' do
      assert_equal(1, subject.size)
    end
  end

  context 'when OrderedFields is overridden' do
    let(:cop_config) { { 'OrderedFields' => ['address_city', 'address_zip_code'] } }
    let(:expected_message) { 'Address fields must appear in order: city, zip_code.' }

    let(:source) do
      <<~ERB
        <%= render 'shared/icon_text_field', attribute: :address_zip_code %>
        <%= render 'shared/icon_text_field', attribute: :address_city %>
      ERB
    end

    it 'registers an offense for the overridden order' do
      assert_equal(1, subject.size)
      assert_equal(expected_message, subject.first.message)
    end
  end
end

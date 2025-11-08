require 'spec_helper'

describe Usuario do
  it 'crea una instancia de Usuario' do
    email = 'acolman@fi.uba.ar'
    nombre = 'agustin'
    username = 'agustincolman'
    usuario = described_class.new(email, nombre, username)
    expect(usuario).to have_attributes(email:, nombre:, username:)
  end
end

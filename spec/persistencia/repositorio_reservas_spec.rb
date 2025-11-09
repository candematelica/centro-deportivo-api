require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_reservas'

describe RepositorioReservas, integration: true do
  it 'deberia guardar y asignar id si el usuario es nuevo' do
    reserva = Reserva.new(1, Date.today, '18:00', 1, 1)
    described_class.new.save(reserva)
    expect(reserva.id).not_to be_nil
  end
end

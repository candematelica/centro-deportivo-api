require 'spec_helper'
require_relative '../../dominio/reserva'

describe Reserva do
  it 'crea una instancia de Reserva' do
    reserva = described_class.new(1, '11-10-2025', '10:00', 42, 1)
    expect(reserva).to have_attributes(actividad_id: 1, fecha: '11-10-2025', horario: '10:00', usuario_id: 42, cancha_id: 1)
  end
end

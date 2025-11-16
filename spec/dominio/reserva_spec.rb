require 'spec_helper'
require_relative '../../dominio/reserva'

describe Reserva do
  it 'crea una instancia de Reserva' do
    reserva = described_class.new(1, '11-10-2025', '10:00', 42, 1)
    expect(reserva).to have_attributes(actividad_id: 1, fecha: '11-10-2025', horario: '10:00', usuario_id: 42, cancha_id: 1)
  end

  it 'crear reserva abierta' do
    reserva = described_class.new(2, '15-11-2025', '15:00', 43, 1, 'abierta', 1)
    expect(reserva).to have_attributes(actividad_id: 2, fecha: '15-11-2025', horario: '15:00', usuario_id: 43, cancha_id: 1, id: 1, tipo: 'abierta')
  end

  it 'crear reserva cerrada' do
    reserva = described_class.new(3, '20-12-2025', '18:00', 44, 2, 'cerrada', 2)
    expect(reserva).to have_attributes(actividad_id: 3, fecha: '20-12-2025', horario: '18:00', usuario_id: 44, cancha_id: 2, id: 2, tipo: 'cerrada')
  end
end

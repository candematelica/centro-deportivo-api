require 'spec_helper'
require_relative '../../dominio/reserva'
require_relative '../../dominio/turno'

describe Reserva do
  describe ReservaAbierta do
    it 'crear reserva abierta' do
      reserva = described_class.new(2, Turno.new('15:00', '16:00'), 43, 1)
      expect(reserva).to have_attributes(actividad_id: 2, turno: an_instance_of(Turno), usuario_id: 43, cancha_id: 1)
    end
  end

  describe ReservaCerrada do
    it 'crear reserva cerrada' do
      reserva = described_class.new(3, Turno.new('18:00', '19:00'), 44, 2)
      expect(reserva).to have_attributes(actividad_id: 3, turno: an_instance_of(Turno), usuario_id: 44, cancha_id: 2)
    end
  end
end

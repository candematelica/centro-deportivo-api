require 'spec_helper'
require_relative '../../dominio/reserva_factory'
require_relative '../../dominio/turno'

describe ReservaFactory do
  it 'crea una reserva abierta correctamente' do
    turno = Turno.new('2024-07-01', '10:00-11:00')
    reserva = described_class.crear(Reserva::RESERVA_ABIERTA, 1, turno, 42, 1)

    expect(reserva).to be_a(ReservaAbierta)
    expect(reserva).to have_attributes(actividad_id: 1, turno:, usuario_id: 42, cancha_id: 1)
    expect(reserva.estado).to eq(Reserva::ESTADO_INCOMPLETA)
  end

  it 'crea una reserva cerrada correctamente' do
    turno = Turno.new('2024-07-02', '12:00-13:00')
    reserva = described_class.crear(Reserva::RESERVA_CERRADA, 2, turno, 43, 2)

    expect(reserva).to be_a(ReservaCerrada)
    expect(reserva).to have_attributes(actividad_id: 2, turno:, usuario_id: 43, cancha_id: 2)
    expect(reserva.estado).to eq(Reserva::ESTADO_CONFIRMADA)
  end

  it 'lanza un error para un tipo de reserva invalido' do
    turno = Turno.new('2024-07-03', '14:00-15:00')

    expect do
      described_class.crear('tipo_invalido', 3, turno, 44, 3)
    end.to raise_error(TipoDeReservaInvalidoError)
  end
end

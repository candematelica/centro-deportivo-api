require 'integration_helper'
require_relative '../../dominio/usuario'
require_relative '../../persistencia/repositorio_reservas'
require_relative '../../dominio/reserva'
require_relative '../../dominio/reserva_factory'

describe RepositorioReservas, integration: true do
  let(:repositorio) { described_class.new }

  it 'deberia guardar y asignar id si el usuario es nuevo' do
    reserva = Reserva.new(1, Turno.new('18:00', Date.today), 1, 1)
    repositorio.save(reserva)
    expect(reserva.id).not_to be_nil
  end

  describe 'find_by_fecha_horario_cancha_ids' do
    it 'deberia recuperar las reservas por cancha_ids, fecha y horario' do
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('14:30', Date.new(2025, 11, 9)), 1, 1))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('14:30', Date.new(2025, 11, 9)), 2, 2))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('14:30', Date.new(2025, 11, 9)), 3, 3))

      reservas_encontradas = repositorio.find_by_fecha_horario_cancha_ids([1, 2], Date.new(2025, 11, 9), '14:30')

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(usuario_id: 1, cancha_id: 1),
        have_attributes(usuario_id: 2, cancha_id: 2)
      )
    end
  end

  describe 'find_by_fecha_cancha_ids' do
    it 'deberia recuperar las reservas por cancha_ids y fecha' do
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('10:00', Date.new(2025, 11, 10)), 1, 1))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('11:00', Date.new(2025, 11, 10)), 2, 2))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('12:00', Date.new(2025, 11, 11)), 3, 3))

      reservas_encontradas = repositorio.find_by_fecha_cancha_ids([1, 2], Date.new(2025, 11, 10))

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(usuario_id: 1, cancha_id: 1),
        have_attributes(usuario_id: 2, cancha_id: 2)
      )
    end
  end

  describe 'find_by_usuario' do
    it 'deberia recuperar las reservas por usuario_id' do
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('15:00', Date.new(2025, 11, 12)), 1, 1))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 2, Turno.new('16:00', Date.new(2025, 11, 12)), 1, 2))

      reservas_encontradas = repositorio.find_by_usuario(1)

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(turno: have_attributes(fecha: Date.new(2025, 11, 12), horario: '15:00')),
        have_attributes(turno: have_attributes(fecha: Date.new(2025, 11, 12), horario: '16:00'))
      )
    end
  end

  describe 'find_by_actividad_id' do
    it 'debería recuperar las reservas por actividad_id' do
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('18:00', Date.new(2025, 11, 13)), 1, 1))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('19:00', Date.new(2025, 11, 14)), 2, 2))
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 2, Turno.new('20:00', Date.new(2025, 11, 15)), 3, 3))

      reservas_encontradas = repositorio.find_by_actividad_id(1)

      expect(reservas_encontradas.size).to eq(2)
      expect(reservas_encontradas).to include(
        have_attributes(turno: have_attributes(fecha: Date.new(2025, 11, 13), horario: '18:00')),
        have_attributes(turno: have_attributes(fecha: Date.new(2025, 11, 14), horario: '19:00'))
      )
    end
  end

  describe 'find_by_confirmadas_en_dia_y_canchas' do
    it 'deberia recuperar las reservas confirmadas por dia de semana y canchas' do
      canchas = [instance_double('Cancha', id: 1), instance_double('Cancha', id: 2)]

      # A incluir
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('15:00', Date.new(2025, 11, 17)), 1, 1, nil, Reserva::ESTADO_CONFIRMADA)) # Lunes
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('16:00', Date.new(2025, 11, 17)), 2, 2, nil, Reserva::ESTADO_CONFIRMADA)) # Lunes

      # A excluir
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('17:00', Date.new(2025, 11, 18)), 1, 1, nil, Reserva::ESTADO_CONFIRMADA)) # Martes
      repositorio.save(ReservaFactory.crear(Reserva::RESERVA_CERRADA, 1, Turno.new('18:00', Date.new(2025, 11, 17)), 2, 2, nil, Reserva::ESTADO_CANCELADA)) # Lunes pero cancelada

      reservas_encontradas = repositorio.find_by_confirmadas_en_dia_y_canchas('lunes', canchas)

      expect(reservas_encontradas).to contain_exactly(
        have_attributes(turno: have_attributes(fecha: Date.new(2025, 11, 17), horario: '15:00')),
        have_attributes(turno: have_attributes(fecha: Date.new(2025, 11, 17), horario: '16:00'))
      )
    end
  end
end

require 'spec_helper'

require_relative '../../dominio/notificacion'
require_relative '../../persistencia/repositorio_notificaciones'

describe RepositorioNotificaciones, integration: true do
  let(:reservas) do
    [instance_double('Reserva', id: 10), instance_double('Reserva', id: 20)]
  end
  let(:usuarios) do
    [instance_double('Usuario', id: 1), instance_double('Usuario', id: 2)]
  end
  let(:repositorio_usuarios) { instance_double('RepositorioUsuarios') }
  let(:repositorio_reservas) { instance_double('RepositorioReservas') }
  let(:repositorio) { described_class.new(repositorio_usuarios, repositorio_reservas) }

  before(:each) do
    allow(repositorio_usuarios).to receive(:find).with(1).and_return(usuarios[0])
    allow(repositorio_usuarios).to receive(:find).with(2).and_return(usuarios[1])
    allow(repositorio_reservas).to receive(:find).with(10).and_return(reservas[0])
    allow(repositorio_reservas).to receive(:find).with(20).and_return(reservas[1])
  end

  it 'deberia guardar y asignar id si la notificacion es nueva' do
    notificacion = NotificacionReservaAbiertaCompletada.new(usuarios[0], reservas[0])
    repositorio.save(notificacion)
    expect(notificacion.id).not_to be_nil
  end

  describe 'find' do
    it 'deberia recuperar los diferentes tipos de notificaciones correctamente' do
      repositorio.save(NotificacionReservaAbiertaCompletada.new(usuarios[0], reservas[0]))
      repositorio.save(NotificacionReservaAbiertaCancelada.new(usuarios[1], reservas[1]))

      notificaciones = repositorio.all
      expect(notificaciones.size).to eq(2)
      expect(notificaciones[0]).to be_a(NotificacionReservaAbiertaCompletada)
        .and have_attributes(usuario: usuarios[0], reserva: reservas[0], estado: Notificacion::ESTADO_PENDIENTE)
      expect(notificaciones[1]).to be_a(NotificacionReservaAbiertaCancelada)
        .and have_attributes(usuario: usuarios[1], reserva: reservas[1], estado: Notificacion::ESTADO_PENDIENTE)
    end
  end

  describe 'find_by_estado' do
    it 'deberia recuperar todas las notificaciones por estado' do
      repositorio.save(NotificacionReservaAbiertaCompletada.new(usuarios[0], reservas[0], Notificacion::ESTADO_PENDIENTE))
      repositorio.save(NotificacionReservaAbiertaCancelada.new(usuarios[1], reservas[1], Notificacion::ESTADO_PENDIENTE))
      repositorio.save(NotificacionReservaAbiertaCompletada.new(usuarios[0], reservas[0], Notificacion::ESTADO_ENVIADA))
      repositorio.save(NotificacionReservaAbiertaCancelada.new(usuarios[0], reservas[0], Notificacion::ESTADO_ENVIADA))

      notificaciones_encontradas = repositorio.find_by_estado(Notificacion::ESTADO_PENDIENTE)
      expect(notificaciones_encontradas.size).to eq(2)
      expect(notificaciones_encontradas).to include(
        have_attributes(tipo: NotificacionReservaAbiertaCompletada::TIPO, estado: Notificacion::ESTADO_PENDIENTE),
        have_attributes(tipo: NotificacionReservaAbiertaCancelada::TIPO, estado: Notificacion::ESTADO_PENDIENTE)
      )
    end
  end

  describe 'actualizar_estado_multiple' do
    it 'deberia actualizar el estado de multiples notificaciones' do # rubocop:disable RSpec/ExampleLength
      notificacion1 = NotificacionReservaAbiertaCompletada.new(usuarios[0], reservas[0], Notificacion::ESTADO_PENDIENTE)
      notificacion2 = NotificacionReservaAbiertaCancelada.new(usuarios[1], reservas[1], Notificacion::ESTADO_PENDIENTE)
      repositorio.save(notificacion1)
      repositorio.save(notificacion2)

      repositorio.actualizar_estado_multiple([notificacion1, notificacion2], Notificacion::ESTADO_ENVIADA)

      notificaciones_actualizadas = repositorio.find_by_estado(Notificacion::ESTADO_ENVIADA)
      expect(notificaciones_actualizadas.size).to eq(2)
      expect(notificaciones_actualizadas).to include(
        have_attributes(id: notificacion1.id, estado: Notificacion::ESTADO_ENVIADA),
        have_attributes(id: notificacion2.id, estado: Notificacion::ESTADO_ENVIADA)
      )
    end
  end
end

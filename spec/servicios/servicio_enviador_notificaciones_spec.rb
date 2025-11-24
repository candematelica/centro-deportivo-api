require_relative '../../servicios/servicio_enviador_notificaciones'

describe ServicioEnviadorNotificaciones do
  let(:repositorio_notificaciones) { instance_double('RepositorioNotificaciones') }
  let(:servicio) { described_class.new(repositorio_notificaciones) }
  let(:notificacion) { instance_double('Notificacion') }

  describe '#enviar' do
    it 'deberia guardar la notificacion usando el repositorio' do
      expect(repositorio_notificaciones).to receive(:save).with(notificacion)
      servicio.enviar(notificacion)
    end
  end
end

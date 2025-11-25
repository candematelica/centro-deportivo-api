require_relative '../../casos_de_uso/consumir_notificaciones_pendientes'

describe ConsumirNotificacionesPendientes do
  let(:repositorio_notificaciones) { instance_double('RepositorioNotificaciones') }
  let(:caso_de_uso) { described_class.new(repositorio_notificaciones) }

  let(:notificaciones_pendientes) do
    [
      instance_double('Notificacion', id: 1, estado: Notificacion::ESTADO_PENDIENTE),
      instance_double('Notificacion', id: 2, estado: Notificacion::ESTADO_PENDIENTE),
      instance_double('Notificacion', id: 3, estado: Notificacion::ESTADO_PENDIENTE)
    ]
  end

  describe '#ejecutar' do
    it 'deberia consumir todas las notificaciones pendientes' do
      allow(repositorio_notificaciones).to receive(:find_by_estado).with(Notificacion::ESTADO_PENDIENTE).and_return(notificaciones_pendientes)
      allow(repositorio_notificaciones).to receive(:actualizar_estado_multiple).with(notificaciones_pendientes, Notificacion::ESTADO_ENVIADA)

      resultado = caso_de_uso.ejecutar

      expect(resultado).to eq(notificaciones_pendientes)
    end
  end
end

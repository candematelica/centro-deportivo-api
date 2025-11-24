require_relative '../../dominio/notificacion'

describe Notificacion do
  describe 'schema' do
    it 'tiene los atributos esperados' do
      expect(described_class.instance_methods(true)).to include(:tipo, :usuario, :estado)
    end
  end

  describe NotificacionReservaAbiertaCompletada do
    describe 'schema' do
      it 'tiene los atributos esperados' do
        expect(described_class.instance_methods(true)).to include(:tipo, :usuario, :estado, :reserva)
      end
    end
  end

  describe NotificacionReservaAbiertaCancelada do
    describe 'schema' do
      it 'tiene los atributos esperados' do
        expect(described_class.instance_methods(true)).to include(:tipo, :usuario, :estado, :reserva)
      end
    end
  end

  describe NotificacionFactory do
    let(:reserva) { instance_double('Reserva', id: 1) }
    let(:usuario) { instance_double('Usuario', id: 1) }

    it 'crea una notificación de reserva abierta completada correctamente' do
      notificacion = described_class.crear_notificacion_por_tipo(
        NotificacionReservaAbiertaCompletada::TIPO,
        usuario,
        nil,
        reserva:
      )

      expect(notificacion).to be_a(NotificacionReservaAbiertaCompletada)
      expect(notificacion.usuario).to eq(usuario)
      expect(notificacion.reserva).to eq(reserva)
    end

    it 'crea una notificación de reserva abierta cancelada correctamente' do
      notificacion = described_class.crear_notificacion_por_tipo(
        NotificacionReservaAbiertaCancelada::TIPO,
        usuario,
        nil,
        reserva:
      )

      expect(notificacion).to be_a(NotificacionReservaAbiertaCancelada)
      expect(notificacion.usuario).to eq(usuario)
      expect(notificacion.reserva).to eq(reserva)
    end
  end
end

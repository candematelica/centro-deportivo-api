# Clase utilitaria para switchear entre proveedores en tests,
# y que los servicios siempre referencien al proveedor actual
# mediante este proxy.
class ProveedorProxy
  def initialize(proveedor_proc)
    @proveedor_proc = proveedor_proc
  end

  def method_missing(method, *args, &block)
    @proveedor_proc.call.send(method, *args, &block)
  end

  def respond_to_missing?(method, include_private = false)
    @proveedor_proc.call.respond_to?(method, include_private) || super
  end
end

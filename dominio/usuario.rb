class Usuario
  attr_reader :email, :updated_on, :created_on, :nombre, :username
  attr_accessor :id

  def initialize(email, nombre, username, id = nil)
    @email = email
    @nombre = nombre
    @username = username
    @id = id
  end
end

# language: es
Característica: Registro de Usuario
  Antecedentes:
    Dado que mi nombre de usuario es "agus"
  @wip
  Escenario: US3.1 - Registro exitosa de un usuario
    Dado que inicio el proceso de registro
    Cuando completo el proceso con el nombre "Agustín" e email "agustin@fi.uba.ar"
    Entonces mi usuario se registra exitosamente

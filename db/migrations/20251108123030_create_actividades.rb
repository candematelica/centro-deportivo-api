Sequel.migration do
  up do
    create_table(:actividades) do
      primary_key :id
      String :nombre
      Integer :participantes
      Float :precio
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:actividades)
  end
end

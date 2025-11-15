Sequel.migration do
  up do
    alter_table(:usuarios) do
      add_column :reputacion_reservas_totales, Integer
      add_column :reputacion_reservas_ausentes, Integer
    end
  end

  down do
    alter_table(:usuarios) do
      drop_column :reputacion_reservas_totales
      drop_column :reputacion_reservas_ausentes
    end
  end
end

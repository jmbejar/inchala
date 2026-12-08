# Idempotente: se puede correr varias veces.
Setting.current

{
  "supplement" => [ "Ormus", "Microorganismos nativos", "Vinagre de manzana", "Orégano", "Humus" ],
  "control" => [ "Lote", "Cerco eléctrico", "Solar / cámaras" ]
}.each do |kind, names|
  names.each { |name| Item.find_or_create_by!(kind:, name:) }
end

{ "Cambio de parcela" => 7, "Paja / limpieza de nidales" => 15, "Limpieza de perchas y pisos" => 30 }.each do |name, days|
  Item.find_or_create_by!(kind: "chore", name:) { _1.frequency_days = days }
end

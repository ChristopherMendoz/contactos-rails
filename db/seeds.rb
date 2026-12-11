# Datos de ejemplo con información ficticia (los correos usan example.com).
# Se puede ejecutar varias veces: find_or_create_by! no duplica por email.
contactos = [
  { name: "Ana Torres", email: "ana.torres@example.com", phone: "555-010-1001", notes: "Compañera del curso de Ruby." },
  { name: "Luis Ramírez", email: "luis.ramirez@example.com", phone: "+52 5550101002", notes: "Proveedor de papelería." },
  { name: "María Fernández", email: "maria.fernandez@example.com", phone: "555-010-1003", notes: nil },
  { name: "Carlos Núñez", email: "carlos.nunez@example.com", phone: nil, notes: "Prefiere que lo contacten por correo." },
  { name: "Sofía Vargas", email: "sofia.vargas@example.com", phone: "555-010-1005", notes: "Reunión pendiente para el lunes." }
]

contactos.each do |datos|
  Contact.find_or_create_by!(email: datos[:email]) do |contacto|
    contacto.assign_attributes(datos)
  end
end

puts "Contactos en la base de datos: #{Contact.count}"

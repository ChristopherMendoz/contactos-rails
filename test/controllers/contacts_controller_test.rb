require "test_helper"

class ContactsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @zoe = Contact.create!(name: "Zoe Ruiz", email: "zoe@example.com", notes: "Conocida en la feria")
    @ana = Contact.create!(name: "Ana Pérez", email: "ana@example.com", phone: "555-123-4567")
  end

  test "la raíz muestra la lista de contactos" do
    get root_path
    assert_response :success
    assert_select "h1", "Contactos"
  end

  test "index lista los contactos ordenados por nombre" do
    get contacts_path
    assert_response :success
    assert_select "tbody tr", 2
    assert_select "tbody tr:first-child td:first-child", "Ana Pérez"
    assert_select "tbody tr:last-child td:first-child", "Zoe Ruiz"
  end

  test "index muestra un mensaje cuando no hay contactos" do
    Contact.delete_all
    get contacts_path
    assert_response :success
    assert_select "table", false
    assert_select "p", "Todavía no hay contactos."
  end

  test "show muestra los datos del contacto" do
    get contact_path(@ana)
    assert_response :success
    assert_select "h1", "Ana Pérez"
    assert_select "dd", "ana@example.com"
    assert_select "dd", "555-123-4567"
  end

  test "show indica cuando faltan teléfono y notas" do
    get contact_path(@zoe)
    assert_select "dd", "Sin teléfono"
    assert_select "dd", "Conocida en la feria"
  end

  test "show muestra las notas como texto y no como HTML" do
    contacto = Contact.create!(name: "Eva Díaz", email: "eva@example.com", notes: "<script>alert(1)</script>")
    get contact_path(contacto)
    assert_select "dd script", false
    assert_select "dd", text: "<script>alert(1)</script>"
  end

  test "show de un contacto inexistente responde 404" do
    get contact_path(id: 0)
    assert_response :not_found
  end

  test "new muestra el formulario" do
    get new_contact_path
    assert_response :success
    assert_select "form[action=?]", contacts_path
    assert_select "input[name=?]", "contact[email]"
  end

  test "create con datos válidos guarda y redirige al contacto" do
    assert_difference("Contact.count", 1) do
      post contacts_path, params: { contact: { name: "Luis Gómez", email: "luis@example.com", phone: "555-987-6543" } }
    end
    assert_redirected_to contact_path(Contact.find_by!(email: "luis@example.com"))
    follow_redirect!
    assert_select ".aviso-notice", "Contacto creado correctamente."
  end

  test "create con datos inválidos muestra los errores en español" do
    assert_no_difference("Contact.count") do
      post contacts_path, params: { contact: { name: "", email: "no-es-un-email" } }
    end
    assert_response :unprocessable_entity
    assert_select ".errores li", "Nombre no puede estar en blanco"
    assert_select ".errores li", "Correo electrónico no tiene un formato válido"
  end

  test "create con email repetido muestra el error de unicidad" do
    assert_no_difference("Contact.count") do
      post contacts_path, params: { contact: { name: "Otra Ana", email: "ANA@example.com" } }
    end
    assert_response :unprocessable_entity
    assert_select ".errores li", "Correo electrónico ya está en uso"
  end

  test "create ignora parámetros no permitidos" do
    post contacts_path, params: { contact: { name: "Luis Gómez", email: "luis@example.com", id: 999, created_at: 1.year.ago } }
    assert_not_equal 999, Contact.find_by!(email: "luis@example.com").id
    assert Contact.find_by!(email: "luis@example.com").created_at > 1.day.ago
  end

  test "edit muestra el formulario con los datos actuales" do
    get edit_contact_path(@ana)
    assert_response :success
    assert_select "input[name=?][value=?]", "contact[name]", "Ana Pérez"
  end

  test "update con datos válidos cambia el contacto y redirige" do
    patch contact_path(@ana), params: { contact: { name: "Ana María Pérez" } }
    assert_redirected_to contact_path(@ana)
    assert_equal "Ana María Pérez", @ana.reload.name
    follow_redirect!
    assert_select ".aviso-notice", "Contacto actualizado correctamente."
  end

  test "update con datos inválidos muestra errores y no cambia nada" do
    patch contact_path(@ana), params: { contact: { name: "", email: "ana@example.com" } }
    assert_response :unprocessable_entity
    assert_select ".errores li", "Nombre no puede estar en blanco"
    assert_equal "Ana Pérez", @ana.reload.name
  end

  test "update de un contacto inexistente responde 404" do
    patch contact_path(id: 0), params: { contact: { name: "X" } }
    assert_response :not_found
  end

  test "destroy elimina el contacto y redirige a la lista con aviso" do
    assert_difference("Contact.count", -1) do
      delete contact_path(@ana)
    end
    assert_redirected_to contacts_path
    assert_response :see_other
    follow_redirect!
    assert_select ".aviso-notice", "Contacto eliminado correctamente."
  end

  test "destroy de un contacto inexistente responde 404" do
    assert_no_difference("Contact.count") do
      delete contact_path(id: 0)
    end
    assert_response :not_found
  end

  test "index y show tienen botón eliminar con confirmación" do
    get contacts_path
    assert_select "form[action=?][data-turbo-confirm]", contact_path(@ana)
    get contact_path(@ana)
    assert_select "form[action=?][data-turbo-confirm*=?]", contact_path(@ana), "Ana Pérez"
  end
end

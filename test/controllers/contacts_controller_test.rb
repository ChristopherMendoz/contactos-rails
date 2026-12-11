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
end

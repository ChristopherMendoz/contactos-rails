require "test_helper"

class ContactTest < ActiveSupport::TestCase
  def contacto_valido(atributos = {})
    Contact.new({ name: "Ana Pérez", email: "ana@example.com", phone: "555-123-4567" }.merge(atributos))
  end

  test "es válido con datos correctos" do
    assert contacto_valido.valid?
  end

  test "el nombre es obligatorio" do
    contacto = contacto_valido(name: "")
    assert_not contacto.valid?
    assert_includes contacto.errors.full_messages, "Nombre no puede estar en blanco"
  end

  test "el nombre debe tener al menos 2 caracteres" do
    assert_not contacto_valido(name: "A").valid?
  end

  test "el email es obligatorio" do
    contacto = contacto_valido(email: "")
    assert_not contacto.valid?
    assert_includes contacto.errors.full_messages, "Correo electrónico no puede estar en blanco"
  end

  test "el email debe tener formato válido" do
    contacto = contacto_valido(email: "no-es-un-email")
    assert_not contacto.valid?
    assert_includes contacto.errors.full_messages, "Correo electrónico no tiene un formato válido"
  end

  test "el email debe ser único sin importar mayúsculas ni espacios" do
    contacto_valido.save!
    duplicado = contacto_valido(email: "  ANA@example.com ")
    assert_not duplicado.valid?
    assert_includes duplicado.errors.full_messages, "Correo electrónico ya está en uso"
  end

  test "el email se normaliza a minúsculas sin espacios" do
    assert_equal "ana@example.com", contacto_valido(email: "  ANA@Example.com ").email
  end

  test "el teléfono es opcional" do
    assert contacto_valido(phone: "").valid?
    assert contacto_valido(phone: nil).valid?
  end

  test "el teléfono rechaza letras y longitudes inválidas" do
    assert_not contacto_valido(phone: "abc1234567").valid?
    assert_not contacto_valido(phone: "123").valid?
    assert_not contacto_valido(phone: "1" * 16).valid?
  end

  test "el teléfono acepta dígitos, +, guiones y espacios" do
    assert contacto_valido(phone: "+52 555-1234567").valid?
  end

  test "la base de datos impide emails duplicados aunque se omita la validación" do
    contacto_valido.save!
    assert_raises(ActiveRecord::RecordNotUnique) do
      contacto_valido.save(validate: false)
    end
  end

  test "ordenados devuelve los contactos por nombre" do
    Contact.create!(name: "Zoe", email: "zoe@example.com")
    Contact.create!(name: "Ana", email: "ana@example.com")
    assert_equal %w[Ana Zoe], Contact.ordenados.pluck(:name)
  end

  test "buscar filtra por nombre o email sin distinguir mayúsculas" do
    Contact.create!(name: "Ana Pérez", email: "ana@example.com")
    Contact.create!(name: "Luis Gómez", email: "luis@otro.com")
    assert_equal [ "Ana Pérez" ], Contact.buscar("ANA").pluck(:name)
    assert_equal [ "Luis Gómez" ], Contact.buscar("otro.com").pluck(:name)
  end

  test "buscar sin texto devuelve todos los contactos" do
    Contact.create!(name: "Ana Pérez", email: "ana@example.com")
    assert_equal 1, Contact.buscar("").count
    assert_equal 1, Contact.buscar(nil).count
  end

  test "buscar trata % como texto literal" do
    Contact.create!(name: "Ana Pérez", email: "ana@example.com")
    assert_empty Contact.buscar("%")
  end
end

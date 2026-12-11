class ContactsController < ApplicationController
  before_action :set_contact, only: %i[show edit update destroy]

  def index
    @contacts = Contact.ordenados
  end

  def show
  end

  def new
    @contact = Contact.new
  end

  def create
    @contact = Contact.new(contact_params)

    if @contact.save
      redirect_to @contact, notice: "Contacto creado correctamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @contact.update(contact_params)
      redirect_to @contact, notice: "Contacto actualizado correctamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @contact.destroy
    # 303 See Other: Turbo lo necesita para seguir la redirección tras un DELETE.
    redirect_to contacts_path, notice: "Contacto eliminado correctamente.", status: :see_other
  end

  private

  def set_contact
    @contact = Contact.find(params[:id])
  end

  # Strong params: solo se aceptan estos campos del formulario.
  def contact_params
    params.expect(contact: %i[name email phone notes])
  end
end

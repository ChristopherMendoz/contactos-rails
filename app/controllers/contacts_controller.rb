class ContactsController < ApplicationController
  before_action :set_contact, only: :show

  def index
    @contacts = Contact.ordenados
  end

  def show
  end

  private

  def set_contact
    @contact = Contact.find(params[:id])
  end
end

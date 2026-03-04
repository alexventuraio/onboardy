class PolicyDocumentsController < ApplicationController
  def index
    @documents = PolicyDocument.order(created_at: :desc)
  end

  def new
    @document = PolicyDocument.new
  end

  def create
    @document = PolicyDocument.new(document_params)

    if @document.save
      redirect_to policy_documents_path, notice: "Document uploaded! Processing will begin shortly."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @document = PolicyDocument.find(params[:id])
    @document.destroy
    redirect_to policy_documents_path, notice: "Document deleted."
  end

  private

  def document_params
    params.require(:policy_document).permit(:title, :content)
  end
end

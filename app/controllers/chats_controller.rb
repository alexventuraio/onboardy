class ChatsController < ApplicationController
  def show
    @conversation = if params[:id] == "new"
      Conversation.create!(title: "New Chat")
    else
      Conversation.find(params[:id])
    end

    @messages = @conversation.messages.order(:created_at)
  end

  def ask
    @conversation = Conversation.find(params[:id])

    QaService.new(params[:question], conversation: @conversation).call

    @messages = @conversation.messages.order(:created_at)

    respond_to do |format|
      format.turbo_stream

      format.html { redirect_to chat_path(@conversation) }
    end
  end
end

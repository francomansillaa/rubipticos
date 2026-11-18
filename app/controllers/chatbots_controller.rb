class ChatbotsController < ApplicationController
  allow_unauthenticated_access

  def show
    conversation = ChatbotConversation.new(session: session)
    @timeline = conversation.timeline
    @options = conversation.options
  end

  def update
    ChatbotConversation.new(session: session).go_to(params[:node].to_s)

    redirect_to chatbot_path
  end
end

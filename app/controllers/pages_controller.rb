class PagesController < ApplicationController
  def home
    @document_count = PolicyDocument.count
    @ready_count = PolicyDocument.ready.count
  end
end

class AnalysesController < ApplicationController
  def new
  end

  def create
    if params[:photo].blank?
      @error = "Veuillez selectionner une photo."
      return render :new, status: :unprocessable_entity
    end

    result = AnalyzePhoto.call(photo: params[:photo])

    if result.success?
      @diagnosis = result.diagnosis
    else
      @error = result.error
      render :new, status: :unprocessable_entity
    end
  end
end

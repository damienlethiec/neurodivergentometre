class AnalysesController < ApplicationController
  def new
  end

  def create
    if params[:photo].blank?
      redirect_to new_analysis_path, alert: "Veuillez selectionner une photo."
      return
    end

    result = AnalyzePhoto.call(photo: params[:photo])

    if result.success?
      @diagnosis = result.diagnosis
    else
      redirect_to new_analysis_path, alert: result.error
    end
  end
end

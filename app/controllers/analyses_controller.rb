class AnalysesController < ApplicationController
  rate_limit to: 5, within: 1.minute, only: :create

  def new
  end

  def create
    if params[:photo].blank?
      @error = "Veuillez selectionner une photo."
      return render :new, status: :unprocessable_entity
    end

    @photo_data_url = photo_to_data_url(params[:photo])
    result = AnalyzePhoto.call(photo: params[:photo])

    if result.success?
      @diagnosis = result.diagnosis
    else
      @error = result.error
      render :new, status: :unprocessable_entity
    end
  end

  private

  def photo_to_data_url(photo)
    if %w[image/jpeg image/png image/gif image/webp].include?(photo.content_type)
      data = Base64.strict_encode64(photo.read)
      photo.rewind
      "data:#{photo.content_type};base64,#{data}"
    else
      converted = ImageProcessing::Vips.source(photo.tempfile.path).convert("jpeg").call
      data = Base64.strict_encode64(File.read(converted.path))
      "data:image/jpeg;base64,#{data}"
    end
  end
end

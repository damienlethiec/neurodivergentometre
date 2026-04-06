class AnalysesController < ApplicationController
  rate_limit to: 5, within: 1.minute, only: :create

  def new
    @quiz_questions = AnalyzeQuiz.random_questions
  end

  def create
    result = case params[:mode]
    when "message"
      AnalyzeMessage.call(message: params[:message])
    when "quiz"
      allowed_keys = (1..15).map { |i| "q#{i}" }
      AnalyzeQuiz.call(answers: params[:answers]&.permit(*allowed_keys)&.to_h || {})
    else
      if params[:photo].blank?
        @error = I18n.t("errors.photo_blank")
        @quiz_questions = AnalyzeQuiz.random_questions
        return render :new, status: :unprocessable_entity
      end
      @photo_data_url = photo_to_data_url(params[:photo])
      AnalyzePhoto.call(photo: params[:photo])
    end

    if result.success?
      @diagnosis = result.diagnosis
    else
      @error = result.error
      @quiz_questions = AnalyzeQuiz.random_questions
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

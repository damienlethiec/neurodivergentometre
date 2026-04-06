require "rails_helper"

RSpec.describe "Analyses" do
  describe "GET /analyses/new" do
    subject(:make_request) { get new_analysis_path }

    it "renders the upload form" do
      make_request

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('type="file"')
      expect(response.body).to include(I18n.t("patients_count", count: ""))
      expect(response.body).to include(I18n.t("cabinet"))
    end
  end

  describe "POST /analyses" do
    subject(:make_request) { post analyses_path, params: params }

    let(:photo) { fixture_file_upload("test_photo.jpg", "image/jpeg") }
    let(:interactor_result) { double(success?: true, diagnosis: "Diagnostic: Test Result") }

    context "with a photo" do
      let(:params) { { photo: photo } }

      before do
        allow(AnalyzePhoto).to receive(:call).and_return(interactor_result)
      end

      it "calls the interactor and renders the result" do
        make_request

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Diagnostic: Test Result")
        expect(AnalyzePhoto).to have_received(:call).with(photo: an_instance_of(ActionDispatch::Http::UploadedFile))
      end

      it "includes the photo as a base64 data URL" do
        make_request

        expect(response.body).to include("data:image/jpeg;base64,")
      end
    end

    context "without a photo" do
      let(:params) { {} }

      it "re-renders new with an error" do
        make_request

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include(I18n.t("errors.photo_blank"))
      end
    end

    context "when rate limited" do
      let(:params) { { photo: photo } }

      before do
        allow(AnalyzePhoto).to receive(:call).and_return(interactor_result)
      end

      it "returns 429 after exceeding the limit" do
        6.times { post analyses_path, params: params }

        expect(response).to have_http_status(:too_many_requests)
      end
    end

    context "when the interactor fails" do
      let(:params) { { photo: photo } }
      let(:interactor_result) { double(success?: false, error: I18n.t("errors.generic")) }

      before do
        allow(AnalyzePhoto).to receive(:call).and_return(interactor_result)
      end

      it "re-renders new with the error" do
        make_request

        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.body).to include("Erreur lors de l")
        expect(response.body).to include("analyse")
      end
    end

    context "with mode=message" do
      let(:params) { { mode: "message", message: "J'ai 47 onglets ouverts" } }
      let(:interactor_result) { double(success?: true, diagnosis: "## TDAH") }

      before do
        allow(AnalyzeMessage).to receive(:call).and_return(interactor_result)
      end

      it "calls AnalyzeMessage and renders the result" do
        make_request

        expect(response).to have_http_status(:ok)
        expect(AnalyzeMessage).to have_received(:call).with(message: "J'ai 47 onglets ouverts")
      end
    end

    context "with mode=quiz" do
      let(:params) { { mode: "quiz", answers: { "q1" => "J'ai arrete de compter" } } }
      let(:interactor_result) { double(success?: true, diagnosis: "## TDAH") }

      before do
        allow(AnalyzeQuiz).to receive(:call).and_return(interactor_result)
      end

      it "calls AnalyzeQuiz and renders the result" do
        make_request

        expect(response).to have_http_status(:ok)
        expect(AnalyzeQuiz).to have_received(:call).with(answers: { "q1" => "J'ai arrete de compter" })
      end
    end
  end

  describe "GET /" do
    it "routes to analyses#new" do
      get root_path

      expect(response).to have_http_status(:ok)
    end
  end
end

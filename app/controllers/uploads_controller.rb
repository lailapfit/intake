class UploadsController < ApplicationController
  before_action :set_upload, only: [:show]

  def index
    @pagy, @uploads = pagy(UploadQuery.call(params))
    @reviewing = Upload.find_by(id: params[:reviewing])
  end

  def show
  end

  def create
    return redirect_to root_path, alert: "Choose a file type and a CSV file." if missing_upload_params?

    result = Ingest::ValidateFile.call(
      file_name: params[:file].original_filename,
      file_type: params[:file_type],
      io: params[:file]
    )
    file_upload = result.upload

    if file_upload.loadable?
      # fully valid → "once valid, load into the database", no confirm ceremony
      stats = Ingest::CommitUpload.call(records: result.records, upload: file_upload)
      redirect_to root_path,
                  notice: "#{file_upload.file_name} loaded — #{stats.inserted} inserted, #{stats.updated} updated."
    else
      # any error → review inline on the Files page; nothing was written (all-or-nothing)
      redirect_to root_path(reviewing: file_upload.id)
    end
  end

  private

  def set_upload
    @upload = Upload.find(params[:id])
  end

  # an actual multipart upload, not a string/hash smuggled into the file param
  def missing_upload_params?
    !params[:file].respond_to?(:original_filename) || Upload::FILE_TYPES.exclude?(params[:file_type])
  end
end

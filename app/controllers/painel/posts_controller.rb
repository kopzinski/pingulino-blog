module Painel
  class PostsController < BaseController
    before_action :set_post, only: %i[edit update destroy preview]

    STATUS_FILTERS = %w[draft review published archived].freeze
    TRANSITIONS = { "draft" => :draft, "review" => :review, "publish" => :published, "archive" => :archived }.freeze

    def index
      scope = Post.editable_by(Current.user)
      @counts = scope.group(:status).count
      @status = params[:status].presence_in(STATUS_FILTERS)
      @posts = scope.then { @status ? it.where(status: @status) : it }
                    .includes(:author, :trip, cover_attachment: :blob)
                    .order(updated_at: :desc)
    end

    def create
      author = Current.user.authors.first
      return redirect_to(painel_root_path, alert: "Você ainda não está ligado a nenhum perfil de autor.") unless author

      post = Post.create!(title: "Novo post", author: author, created_by: Current.user, origin: :panel)
      redirect_to edit_painel_post_path(post)
    end

    def edit
    end

    def update
      @post.assign_attributes(post_params)
      if (transition = TRANSITIONS[params[:transition]])
        @post.status = transition
      end

      respond_to do |format|
        if @post.save
          format.html { redirect_to edit_painel_post_path(@post), notice: transition_notice(params[:transition]) }
          format.json { render json: { saved_at: l(@post.updated_at, format: "%H:%M"), slug: @post.slug } }
        else
          format.html { render :edit, status: :unprocessable_entity }
          format.json { render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity }
        end
      end
    end

    def destroy
      @post.destroy!
      redirect_to painel_root_path, notice: "Post apagado."
    end

    def preview
      render "posts/show", layout: "application", locals: { post: @post, preview: true }
    end

    private

    def set_post
      @post = Post.editable_by(Current.user).find(params[:id])
    end

    def post_params
      permitted = params.fetch(:post, {}).permit(:title, :excerpt, :body, :kind, :trip_id, :author_id, :cover,
                                                 :published_at, :tag_list)
      if permitted[:author_id].present? && !Current.user.admin? &&
         !Current.user.author_ids.include?(permitted[:author_id].to_i)
        permitted.delete(:author_id)
      end
      permitted
    end

    def transition_notice(transition)
      {
        "publish" => "Publicado! O post já está no blog.",
        "review" => "Enviado para revisão.",
        "archive" => "Post arquivado. Ele saiu das listas, mas o link continua.",
        "draft" => "O post voltou para rascunho e saiu do blog."
      }.fetch(transition, "Alterações salvas.")
    end
  end
end

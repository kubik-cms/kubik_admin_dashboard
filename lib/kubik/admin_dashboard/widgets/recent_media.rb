# frozen_string_literal: true

module Kubik
  module AdminDashboard
    module Widgets
      class RecentMedia < Base
        MEDIA_LIMIT = 12

        def initialize
          super(id: :recent_media, title: "Recent uploads", width: :full)
        end

        def visible?(context)
          media_model && context.can?(:read, media_model)
        end

        def render(arbre, context)
          uploads = recent_uploads(context)
          media_index_path = context.helpers.admin_kubik_media_uploads_path

          render_panel(arbre) do |_widget, panel_title, panel_css|
            panel panel_title, class: ["kubik-admin-dashboard__panel", panel_css].compact.join(" ") do
              div class: "kubik-admin-dashboard__panel-header-actions" do
                link_to "View all",
                        media_index_path,
                        class: "kubik-admin-dashboard__panel-header-link",
                        data: { turbo_frame: "_top" }
              end

              div class: "kubik-admin-dashboard__panel-body" do
                if uploads.empty?
                  div class: "kubik-admin-dashboard__empty kubik-admin-dashboard__empty--prominent" do
                    span "No uploads yet."
                  end
                else
                  div class: "media_gallery kubik-admin-dashboard__media-grid" do
                    uploads.each do |upload|
                      label =
                        if upload.respond_to?(:gallery_display_name)
                          upload.gallery_display_name
                        else
                          "Upload ##{upload.id}"
                        end
                      edit_path = context.helpers.edit_admin_kubik_media_upload_path(upload)

                      div class: "kubik-media-gallery--media_item_container kubik-admin-dashboard__media-tile" do
                        div class: "kubik-media-gallery--media_item_container--image" do
                          link_to edit_path, data: { turbo_frame: "_top", turbo: false } do
                            if upload.image_data.present? && upload.respond_to?(:image_url)
                              image_tag upload.image_url(:thumb_200x200), alt: label
                            elsif upload.respond_to?(:admin_file_thumbnail)
                              image_tag upload.admin_file_thumbnail, alt: label
                            else
                              span class: "material-symbols-outlined material-icon" do
                                text_node "draft"
                              end
                            end
                          end
                        end
                        div class: "kubik-admin-dashboard__media-tile-label" do
                          span label
                        end
                      end
                    end
                  end
                end
              end
            end
          end
        end

        private

        def media_model
          return @media_model if defined?(@media_model)

          @media_model = defined?(Kubik::MediaUpload) ? Kubik::MediaUpload : nil
        end

        def recent_uploads(_context)
          return [] unless media_model

          media_model.order(created_at: :desc).limit(MEDIA_LIMIT)
        end
      end
    end
  end
end
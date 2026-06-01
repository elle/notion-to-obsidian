module NotionToObsidian
  class ChildPage < Page
    def folder_name
      sanitized_title
    end
  end
end

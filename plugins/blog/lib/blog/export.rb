require "cgi"
require "open3"
require "nokogiri"

module Plugins
  module Blog
    class Export
      STYLES = File.read(File.expand_path("../../assets/print.css", __dir__))
      TYPES = { "txt" => "text/plain; charset=utf-8", "pdf" => "application/pdf" }.freeze

      def initialize(app)
        @app = app
      end

      def call(env)
        match = %r{\A(/post/([^/]+))\.(txt|pdf)\z}.match(env["PATH_INFO"])
        return @app.call(env) unless match && %w[GET HEAD].include?(env["REQUEST_METHOD"])

        path, slug, format = match.captures
        # The regular route decides visibility, including draft access.
        status, headers, body = @app.call(env.merge("PATH_INFO" => path, "REQUEST_URI" => path, "REQUEST_PATH" => path, "REQUEST_METHOD" => "GET"))
        return [status, headers, body] unless status == 200

        html = read_body(body)
        article = Nokogiri::HTML(html, nil, "UTF-8").at_css("#post")
        return [status, headers, [html]] unless article

        document = Document.new(article)
        data = format == "pdf" ? document.pdf : document.text
        headers = headers.dup
        %w[ETag Last-Modified].each { |key| headers.delete(key) }
        headers["Content-Type"] = TYPES.fetch(format)
        headers["Content-Length"] = data.bytesize.to_s
        headers["Content-Disposition"] = %(attachment; filename="#{slug.gsub(/[^a-zA-Z0-9_-]/, "_")}.#{format}")
        headers["Cache-Control"] = "private, no-store"
        [status, headers, env["REQUEST_METHOD"] == "HEAD" ? [] : [data]]
      end

      private

      def read_body(body)
        html = +""
        body.each { |chunk| html << chunk }
        html
      ensure
        body.close if body.respond_to?(:close)
      end

      class Document
        def initialize(article)
          @article = article
          # Never load embedded resources from the article during export.
          article.css("script, style, link, base, meta, img, picture, svg, video, audio, iframe, object, embed, canvas,
                       .post-image, .video-series, .post-toc, .post-video, .galleries-block, .flickr-group-box, .vgwort-counter,
                       .post-footer, .related-posts, .timeago, .footnote-backref").remove
          article.xpath("descendant-or-self::*").each do |node|
            node.attribute_nodes.each do |attribute|
              next if %w[id class colspan rowspan start].include?(attribute.name)
              next if node.name == "a" && attribute.name == "href" && attribute.value.match?(%r{\A(?:https?://|#)}i)

              attribute.remove
            end
          end
        end

        def text
          @article.css("br").each { |br| br.replace("\n") }
          @article.css(".post-head").each do |head|
            title = head.at_css("h1")&.remove
            head.content = [title&.text, head.text.split.join(" ")].compact.join("\n") + "\n\n"
          end
          @article.css("ol").each do |list|
            list.xpath("./li").each.with_index(1) { |li, n| li.prepend_child("#{n}. ") }
          end
          @article.css("ul > li").each { |li| li.prepend_child("• ") }
          @article.css("a[href]").each do |link|
            href = link["href"]
            link.after(Nokogiri::XML::Text.new(" (#{href})", @article.document)) if href.start_with?("http") && link.text != href
          end
          @article.css("p, li, h1, h2, h3, h4, h5, h6, blockquote, pre, tr").each { |node| node.after("\n\n") }
          @article.text.lines.map(&:strip).join("\n")
                  .gsub(/^(•|\d+\.)\n+/, '\\1 ').gsub(/\n{3,}/, "\n\n").strip + "\n"
        end

        def pdf_reference
          url = Ha2itat.C(:blog_pdf_reference).to_s
          return unless url.start_with?("https://")

          label = url.delete_prefix("https://").delete_suffix("/")
          %(<a class="pdf-reference" href="#{CGI.escapeHTML(url)}">#{CGI.escapeHTML(label)}</a>)
        end

        def pdf
          title = CGI.escapeHTML(@article.at_css("h1")&.text.to_s)
          html = <<~HTML
            <!doctype html>
            <html lang="de"><head><meta charset="utf-8"><title>#{title}</title>
            <style>#{STYLES}
            .pdf-reference { position: running(reference); font: 9pt sans-serif; color: #666; }
            @page {
              @bottom-left { content: element(reference); }
              @bottom-center { content: counter(page) " / " counter(pages); font: 9pt sans-serif; color: #666; }
            }
            </style></head><body>#{pdf_reference}#{@article.to_html}</body></html>
          HTML
          bytes, error, status = Open3.capture3("weasyprint", "-e", "utf-8", "-", "-",
                                                stdin_data: html, binmode: true)
          raise "WeasyPrint failed: #{error}" unless status.success? && bytes.start_with?("%PDF-")

          bytes
        end
      end
    end
  end
end

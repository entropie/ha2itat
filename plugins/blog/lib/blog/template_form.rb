module Plugins
  module Blog
    class TemplateForm
      attr_reader :fields, :params

      def initialize(path, fields:, transient: [], handler: nil)
        @path = path
        @fields = fields
        @params = fields + transient
        @handler = handler
      end

      def render(scope, post)
        Haml::Template.new(@path).render(scope, post: post)
      end

      def prepare(post, values)
        values.select! { |key, _| params.include?(key) }
        @handler&.new(post, values)
      end
    end

    def self.template_forms
      @template_forms ||= {}
    end

    def self.template_params
      template_forms.values.flat_map(&:params).uniq
    end

    def self.register_template_form(name, **options)
      path = File.join(template_path, name.to_s, "form.html.haml")
      raise ArgumentError, "Missing template form: #{path}" unless File.file?(path)

      form = TemplateForm.new(path, **options)
      form.params.each do |key|
        if Post.method_defined?(key) || Post.private_method_defined?(key) || template_params.include?(key)
          raise ArgumentError, "Conflicting blog template field: #{key}"
        end
      end
      Post.attr_reader(*form.fields)
      template_forms[name.to_s] = form
    end
  end
end

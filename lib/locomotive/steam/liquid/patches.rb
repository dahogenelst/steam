# Enhance the IF condition to write the following statement:
#
# {% if value is present %}Value is not blank{% endif %}
# {% if 'Hello world' starts_with 'Hello' %}Value starts with 'hello'{% endif %}
#
Liquid::Condition.operators['is'.freeze] = proc { |cond, left, right|  cond.send(:equal_variables, left, right) }
Liquid::Condition.operators['starts_with'.freeze] = proc { |_cond, left, right| left.present? && right.present? && left.starts_with?(right) }

module Liquid

  # {% if value is present %}: blank and empty are the literals of liquid
  class Condition
    @@method_literals = @@method_literals.merge('present' => MethodLiteral.new(:present?, '').freeze)
  end

  # A parsed template keeps its environment, which has an anonymous (strainer) class: a cached (marshaled)
  # template refers to the default environment, the one Steam registers its tags and filters on.
  class Environment
    def _dump(_level)
      ''
    end

    def self._load(_data)
      default
    end
  end

  class ParseContext

    # a cached (marshaled) template keeps its parse context but not the scanner it parsed with
    def marshal_dump
      (instance_variables - [:@string_scanner]).to_h { |name| [name, instance_variable_get(name)] }
    end

    def marshal_load(variables)
      variables.each { |name, value| instance_variable_set(name, value) }
      @string_scanner = StringScanner.new('')
    end

    def []=(option_key, value)
      @options[option_key] = value
    end

    def merge(options)
      @template_options.merge(options)
    end

  end

  module StandardFilters

    private

    # FIXME: Handle DateTime, Date and Time objects, convert them
    # into seconds (integer)
    def to_number(obj)
      case obj
      when Numeric
        obj
      when String
        (obj.strip =~ /^\d+\.\d+$/) ? obj.to_f : obj.to_i
      when DateTime, Date, Time
        obj.to_time.to_i
      else
        0
      end
    end

  end

  class PartialCache

    def self.load(template_name, context:, parse_context:)
      # an include names a snippet, the section tags name their folder
      template_name = "snippets--#{template_name}" unless template_name.include?('--')

      begin
        cached_partials = (context.registers[:cached_partials] ||= {})
        cached = cached_partials[template_name]
        return cached if cached

        file_system = (context.registers[:file_system] ||= ::Liquid::Template.file_system)
        source = file_system.read_template_file(template_name)
        parse_context.partial = true

        partial = ::Liquid::Template.parse(source, parse_context)
        cached_partials[template_name] = partial


      rescue ::Liquid::SyntaxError => e
        # FIXME: we had to reload the template one more time. Not ideal.
        file_system = (context.registers[:file_system] ||= ::Liquid::Template.file_system)
        source = file_system.read_template_file(template_name)
        raise Locomotive::Steam::LiquidError.new(e, template_name, source)
      end
    ensure
      parse_context.partial = false
    end

  end
end

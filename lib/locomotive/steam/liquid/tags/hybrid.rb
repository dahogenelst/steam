module Locomotive
  module Steam
    module Liquid
      module Tags

        class Hybrid < ::Liquid::Block

          def render_as_block?
            @render_as_block
          end

          def parse(tokens)
            if @render_as_block = find_block_delimiter?(tokens)
              super
            else
              @body  = nil
              @blank = false
            end
          end

          # look ahead, from the current token, for the end tag before the next opening one
          def find_block_delimiter?(tokenizer)
            offset = tokenizer.instance_variable_get(:@offset)
            tokenizer.instance_variable_get(:@tokens)[offset..].each do |token|
              next unless token.start_with?(::Liquid::BlockBody::TAGSTART)
              next unless (match = ::Liquid::BlockBody::FullToken.match(token))

              return false if match[2] == @tag_name
              return true  if match[2] == block_delimiter
            end
            false
          end

          def nodelist
            @body&.nodelist || []
          end

        end

      end
    end
  end
end

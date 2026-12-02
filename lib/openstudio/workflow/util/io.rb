# frozen_string_literal: true

# *******************************************************************************
# OpenStudio(R), Copyright (c) Alliance for Sustainable Energy, LLC.
# See also https://openstudio.net/license
# *******************************************************************************

module OpenStudio
  module Workflow
    module Util
      module IO
        def is_windows?
          win_patterns = [
            /bccwin/i,
            /cygwin/i,
            /djgpp/i,
            /mingw/i,
            /mswin/i,
            /wince/i
          ]

          case RUBY_PLATFORM
          when *win_patterns
            return true
          else
            return false
          end
        end

        def popen_command(command)
          result = command
          if is_windows?
            result = command.tr('/', '\\')
          end
          return result
        end

        # Read a text file written by EnergyPlus (eplustbl.htm, eplusout.err, eplusout.end).
        # EnergyPlus writes these files as UTF-8, so they must not be reinterpreted as ISO-8859-1,
        # which turns every non-ASCII character in a name into two garbled ones (issue #86).
        # Files that are not valid UTF-8 are still read as ISO-8859-1.
        #
        # @param [String] path
        # @return [String] UTF-8 encoded content
        #
        def read_energyplus_text(path)
          text = File.binread(path).force_encoding('UTF-8')
          return text if text.valid_encoding?

          text.force_encoding('ISO-8859-1').encode('UTF-8')
        end
      end
    end
  end
end

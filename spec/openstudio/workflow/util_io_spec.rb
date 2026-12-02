# frozen_string_literal: true

# *******************************************************************************
# OpenStudio(R), Copyright (c) Alliance for Sustainable Energy, LLC.
# See also https://openstudio.net/license
# *******************************************************************************

require 'tmpdir'
require_relative './../../spec_helper'

describe 'IO Module' do
  include OpenStudio::Workflow::Util::IO

  it 'reads UTF-8 EnergyPlus output without garbling non-ASCII names' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'eplustbl.htm')
      File.binwrite(path, "<td>K\xC3\xBCCHE</td>".b) # what EnergyPlus writes for a zone named "Kuche" with u-umlaut
      text = read_energyplus_text(path)
      expect(text.encoding).to eq Encoding::UTF_8
      expect(text).to eq "<td>KüCHE</td>"
    end
  end

  it 'falls back to ISO-8859-1 for files that are not valid UTF-8' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'eplusout.err')
      File.binwrite(path, "Zone K\xFCche".b)
      text = read_energyplus_text(path)
      expect(text.encoding).to eq Encoding::UTF_8
      expect(text).to eq "Zone Küche"
    end
  end
end

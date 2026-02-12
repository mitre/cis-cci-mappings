# Example: Using CIS-CCI mappings in an InSpec profile
#
# This example shows how to load CIS Controls mappings and use them
# to tag InSpec controls with CCI/NIST references.

require 'json'

# Load the CIS v8 mapping file
mapping_file = File.join(File.dirname(__FILE__), '..', 'mappings', 'cis-cci-mapping-v8.json')
mapping_data = JSON.parse(File.read(mapping_file))

# Build a lookup hash: cis_id => mapping_entry
cis_mappings = mapping_data['mappings'].each_with_object({}) do |entry, hash|
  hash[entry['cis_id']] = entry
end

# Example 1: Tag a single control
cis_5_4 = cis_mappings['5.4']

control 'cis-5.4' do
  title cis_5_4['cis_title']
  desc "NIST Control: #{cis_5_4['nist_control']}"
  desc 'rationale', cis_5_4['coverage_assessment']

  impact 0.7

  tag cis_controls: ['5.4']
  tag cci: [cis_5_4['primary_cci']['cci']]
  tag nist: [cis_5_4['nist_control']]

  # Add supporting CCIs if present
  if cis_5_4['supporting_ccis'].any?
    supporting_ccis = cis_5_4['supporting_ccis'].map { |sc| sc['cci'] }
    tag cci_supporting: supporting_ccis
  end

  # Your describe blocks here
  describe 'Check for dedicated administrator accounts' do
    skip 'Implementation-specific check'
  end
end

# Example 2: Bulk tag multiple controls
['5.1', '5.2', '5.3', '5.4'].each do |cis_id|
  mapping = cis_mappings[cis_id]
  next unless mapping

  control "cis-#{cis_id}" do
    title mapping['cis_title']

    tag cis_controls: [cis_id]
    tag cci: [mapping['primary_cci']['cci']]
    tag nist: [mapping['nist_control']]

    # Your checks...
  end
end

# Example 3: Filter by NIST control family
# Find all AC (Access Control) related CIS Controls
ac_controls = cis_mappings.select do |_, mapping|
  mapping['nist_control'].start_with?('AC-')
end

puts "Found #{ac_controls.count} CIS Controls that map to AC (Access Control)"
ac_controls.each do |cis_id, mapping|
  puts "  #{cis_id}: #{mapping['primary_cci']['cci']} → #{mapping['nist_control']}"
end

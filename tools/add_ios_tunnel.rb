# iOS project ma "NetBlockTunnel" (VPN extension) target thapne script. Mac ma chalchha.
require 'xcodeproj'

proj_path = ARGV[0] || 'ios/Runner.xcodeproj'
proj = Xcodeproj::Project.open(proj_path)

if proj.targets.any? { |t| t.name == 'NetBlockTunnel' }
  puts 'NetBlockTunnel already chha'
  exit 0
end

app = proj.targets.find { |t| t.name == 'Runner' }
team = app.build_configurations.first.build_settings['DEVELOPMENT_TEAM']

ext = proj.new_target(:app_extension, 'NetBlockTunnel', :ios, '15.0', nil, :swift)

group = proj.main_group.find_subpath('NetBlockTunnel', true)
group.set_source_tree('<group>')
group.set_path('NetBlockTunnel')
src = group.new_reference('PacketTunnelProvider.swift')
group.new_reference('Info.plist')
group.new_reference('NetBlockTunnel.entitlements')
ext.add_file_references([src])
ext.add_system_framework('NetworkExtension')

ext.build_configurations.each do |c|
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.netblock.netblock.tunnel'
  s['INFOPLIST_FILE'] = 'NetBlockTunnel/Info.plist'
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_ENTITLEMENTS'] = 'NetBlockTunnel/NetBlockTunnel.entitlements'
  s['SWIFT_VERSION'] = '5.0'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['SKIP_INSTALL'] = 'YES'
  s['MARKETING_VERSION'] = '1.0'
  s['CURRENT_PROJECT_VERSION'] = '1'
  s['DEVELOPMENT_TEAM'] = team if team
end

app.build_configurations.each do |c|
  c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
end
proj.main_group.find_subpath('Runner', false)&.new_reference('Runner.entitlements')

# Extension lai app bhitra rakhne (Thin Binary script bhanda agadi, natra Xcode "cycle" error dinchha)
embed = app.new_copy_files_build_phase('Embed Foundation Extensions')
embed.dst_subfolder_spec = '13'
bf = embed.add_file_reference(ext.product_reference)
bf.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
app.build_phases.delete(embed)
idx = app.build_phases.index(app.resources_build_phase) || app.build_phases.length - 1
app.build_phases.insert(idx + 1, embed)

app.add_dependency(ext)
proj.save
puts 'NetBlockTunnel target thapiyo'

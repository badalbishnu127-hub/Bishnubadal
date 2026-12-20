Pod::Spec.new do |s|
  s.name             = 'netblock_ios'
  s.version          = '0.0.1'
  s.summary          = 'NetBlock iOS engine'
  s.homepage         = 'https://github.com/Bishnubadal'
  s.license          = { :type => 'MIT' }
  s.author           = { 'NetBlock' => 'dev@netblock.local' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '13.0'
  s.frameworks       = 'NetworkExtension'
  s.swift_version    = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end

Pod::Spec.new do |s|
  s.name             = 'adhan_sound'
  s.version          = '1.0.0'
  s.summary          = 'Pick an audio file and use it as a notification sound.'
  s.homepage         = 'https://github.com/mohamedwagdy581/quran'
  s.license          = { :type => 'Proprietary' }
  s.author           = 'Mohamed Wagdy'
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.0'
end

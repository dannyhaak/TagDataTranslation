Pod::Spec.new do |s|
  s.name             = 'tag_data_translation'
  s.version          = '3.0.0'
  s.summary          = 'GS1 EPC Tag Data Translation for Flutter'
  s.description      = 'Encode and decode SGTIN, SSCC, SGLN, GRAI, and all EPC schemes on iOS.'
  s.homepage         = 'https://www.mimasu.nl'
  s.license          = { :type => 'BSL-1.1', :file => '../LICENSE' }
  s.author           = { 'Mimasu' => 'tdt@mimasu.nl' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.swift_version    = '5.0'

  # NativeAOT static library packaged as XCFramework
  s.vendored_frameworks = 'Frameworks/TagDataTranslation.xcframework'

  # Flutter.framework does not contain a i386 slice
  # dart:ffi looks the functions up by name, so the linker has to be told to keep them
  keep = %w[tdt_translate tdt_try_translate tdt_hex_to_binary tdt_binary_to_hex tdt_free_string].map { |f| "-Wl,-u,_#{f}" }.join(' ')
  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386 x86_64',
    'OTHER_LDFLAGS' => "$(inherited) #{keep}"
  }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386 x86_64' }

  # used by the .NET runtime inside the library
  s.frameworks = 'CoreFoundation', 'CryptoKit', 'Foundation', 'GSS', 'Network', 'Security'
  s.libraries = 'c++', 'icucore', 'z'
end

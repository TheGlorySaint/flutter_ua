#
# CocoaPods support for apps that have Swift Package Manager disabled.
# Run `pod lib lint flutter_ua.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_ua'
  s.version          = '2.0.0'
  s.summary          = 'Retrieve the Android and iOS user agent in Flutter.'
  s.description      = <<-DESC
Retrieve the Android and iOS user agent, WebView user agent and typed device metadata in Flutter.
                       DESC
  s.homepage         = 'https://github.com/TheGlorySaint/flutter_ua'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'lunnnnul' => 'lunnnnul@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'flutter_ua/Sources/flutter_ua/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  s.resource_bundles = {'flutter_ua_privacy' => ['flutter_ua/Sources/flutter_ua/PrivacyInfo.xcprivacy']}
end

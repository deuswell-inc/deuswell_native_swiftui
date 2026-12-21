Pod::Spec.new do |s|
  s.name             = 'deuswell_native_swiftui'
  s.version          = '0.1.0'
  s.summary          = 'Genuine native iOS SwiftUI and UIKit components for Flutter.'
  s.description      = <<-DESC
Reusable Flutter plugin exposing genuine iOS SwiftUI and UIKit controls
(Liquid Glass on iOS 26+, filled fallbacks on iOS 15-25) via UIHostingController,
UiKitView, and per-instance MethodChannels. Zero third-party UI dependencies.
                       DESC
  s.homepage         = 'https://github.com/deuswell/deuswell_native_swiftui'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Deuswell' => 'contact@deuswell.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'deuswell_native_swiftui/Sources/deuswell_native_swiftui/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version    = '5.0'
end

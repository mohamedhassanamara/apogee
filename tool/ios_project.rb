# Keeps ios/Runner.xcodeproj in line with the sources. Safe to run again.
# GEM_PATH=$(ls -d /opt/homebrew/Cellar/cocoapods/*/libexec) ruby tool/ios_project.rb
require 'xcodeproj'
project = Xcodeproj::Project.open(File.expand_path('../ios/Runner.xcodeproj', __dir__))
runner = project.targets.find { |t| t.name == 'Runner' }
group = project.main_group['Runner']
native = group['Native'] || group.new_group('Native', 'Native')
Dir[File.expand_path('../ios/Runner/Native/*.swift', __dir__)].sort.each do |f|
  name = File.basename(f)
  next if native.files.any? { |x| x.path == name }
  runner.source_build_phase.add_file_reference(native.new_reference(name))
end
alarm = '../../assets/audio/alarm.caf' # a notification sound must lie at the top of the bundle
unless group.files.any? { |f| f.path == alarm }
  runner.resources_build_phase.add_file_reference(group.new_reference(alarm))
end
(project.build_configurations + runner.build_configurations).each do |c|
  c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  c.build_settings['TARGETED_DEVICE_FAMILY'] = '1'
end
runner.build_configurations.each { |c| c.build_settings['CODE_SIGN_ENTITLEMENTS'] ||= 'Runner/Lite.entitlements' }
project.save

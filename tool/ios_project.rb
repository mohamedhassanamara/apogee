# Keeps ios/Runner.xcodeproj in line with the sources. Safe to run again.
# GEM_PATH=$(ls -d /opt/homebrew/Cellar/cocoapods/*/libexec) ruby tool/ios_project.rb
#
# Two versions of the app from one target:
#   Full  Screen Time with its four extensions, needs the Family Controls capability
#   Lite  the same app without them: the extensions are neither signed nor embedded
# The widgets belong to both.
require 'xcodeproj'
ROOT = File.expand_path('../ios', __dir__)
project = Xcodeproj::Project.open(File.join(ROOT, 'Runner.xcodeproj'))
runner = project.targets.find { |t| t.name == 'Runner' }
group = project.main_group['Runner']

def add(target, group, path)
  ref = group.files.find { |f| f.path == path } || group.new_reference(path)
  target.source_build_phase.add_file_reference(ref) unless target.source_build_phase.files_references.include?(ref)
  ref
end

native = group['Native'] || group.new_group('Native', 'Native')
Dir[File.join(ROOT, 'Runner/Native/*.swift')].sort.each { |f| add(runner, native, File.basename(f)) }
alarm = '../../assets/audio/alarm.caf' # a notification sound must lie at the top of the bundle
runner.resources_build_phase.add_file_reference(group.new_reference(alarm)) unless group.files.any? { |f| f.path == alarm }

# ---- configurations: Debug-Full, Debug-Lite and so on, beside the three plain ones that behave like Lite
xc = project.files.select { |f| f.path.to_s.end_with?('.xcconfig') }
({ project => nil }.merge(project.targets.to_h { |t| [t, t] })).each_key do |owner|
  %w[Debug Profile Release].each do |mode|
    base = owner.build_configurations.find { |c| c.name == mode } or next
    %w[Full Lite].each do |flavor|
      name = "#{mode}-#{flavor}"
      next if owner.build_configurations.any? { |c| c.name == name }
      c = project.new(Xcodeproj::Project::Object::XCBuildConfiguration)
      c.name = name
      c.build_settings = Marshal.load(Marshal.dump(base.build_settings))
      c.base_configuration_reference = base.base_configuration_reference
      owner.build_configuration_list.build_configurations << c
    end
  end
end

(project.build_configurations + runner.build_configurations).each do |c|
  c.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
  c.build_settings['TARGETED_DEVICE_FAMILY'] = '1'
end

shared = project.main_group['Shared'] || project.main_group.new_group('Shared', 'Shared')
shared_file = add(runner, shared, 'ScreenShared.swift')
widget_file = add(runner, shared, 'WidgetShared.swift')
runner.build_configurations.each do |c|
  full = c.name.end_with?('-Full')
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = '$(APOGEE_ID)'
  s['CODE_SIGN_ENTITLEMENTS'] = full ? 'Runner/Full.entitlements' : 'Runner/Lite.entitlements'
  s['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = [('DEBUG' if c.name.start_with?('Debug')), ('FULL' if full), '$(inherited)'].compact.join(' ')
  # Applies to compiling and to embedding, which is what keeps Lite free of Screen Time.
  full ? s.delete('EXCLUDED_SOURCE_FILE_NAMES') : s['EXCLUDED_SOURCE_FILE_NAMES'] = %w[ScreenShared.swift ScreenMonitor.appex ShieldLook.appex ShieldButtons.appex ScreenReport.appex]
end

# ---- extensions
def phase(runner, name, dst, path)
  p = runner.copy_files_build_phases.find { |x| x.name == name }
  unless p
    p = runner.new_copy_files_build_phase(name)
    p.dst_subfolder_spec = dst
    p.dst_path = path
    # Before the Flutter script that thins the finished bundle, otherwise Xcode reports a cycle.
    thin = runner.build_phases.index { |x| x.respond_to?(:shell_script) && x.shell_script.to_s.include?('embed_and_thin') }
    runner.build_phases.move(p, thin) if thin
  end
  p
end
plugins = phase(runner, 'Embed App Extensions', '13', '')
kits = phase(runner, 'Embed ExtensionKit Extensions', '16', '$(EXTENSIONS_FOLDER_PATH)')

%w[ScreenMonitor ShieldLook ShieldButtons ScreenReport ApogeeWidgets].each do |name|
  kit = name == 'ScreenReport'
  widgets = name == 'ApogeeWidgets'
  target = project.targets.find { |t| t.name == name }
  unless target
    target = project.new_target(:app_extension, name, :ios, '17.0', nil, :swift)
    target.product_type = 'com.apple.product-type.extensionkit-extension' if kit
    target.frameworks_build_phase.clear
    runner.add_dependency(target)
    file = (kit ? kits : plugins).add_file_reference(target.product_reference)
    file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
  end
  g = project.main_group[name] || project.main_group.new_group(name, name)
  add(target, g, "#{name}.swift")
  if widgets
    add(target, g, 'Tokens.gen.swift')
    %w[Bricolage-700 Figtree-500 Figtree-600].each do |font|
      path = "../../assets/fonts/#{font}.ttf"
      ref = g.files.find { |f| f.path == path } || g.new_reference(path)
      target.resources_build_phase.add_file_reference(ref) unless target.resources_build_phase.files_references.include?(ref)
    end
  end
  common = widgets ? widget_file : shared_file
  target.source_build_phase.add_file_reference(common) unless target.source_build_phase.files_references.include?(common)
  %w[Debug Profile Release].product(['', '-Full', '-Lite']).each do |mode, flavor|
    c = target.build_configurations.find { |x| x.name == mode + flavor }
    unless c
      c = project.new(Xcodeproj::Project::Object::XCBuildConfiguration)
      c.name = mode + flavor
      target.build_configuration_list.build_configurations << c
    end
    file = mode == 'Debug' ? 'Debug.xcconfig' : 'Release.xcconfig'
    c.base_configuration_reference = xc.find { |f| f.path.end_with?(file) }
    team = runner.build_configurations.first.build_settings['DEVELOPMENT_TEAM']
    c.build_settings = {
      'PRODUCT_NAME' => '$(TARGET_NAME)', 'PRODUCT_BUNDLE_IDENTIFIER' => "$(APOGEE_ID).#{name}", 'INFOPLIST_FILE' => "#{name}/Info.plist",
      'GENERATE_INFOPLIST_FILE' => 'NO', 'SWIFT_VERSION' => '5.0', 'IPHONEOS_DEPLOYMENT_TARGET' => '17.0', 'TARGETED_DEVICE_FAMILY' => '1',
      'SKIP_INSTALL' => 'YES', 'CODE_SIGN_STYLE' => 'Automatic', 'APPLICATION_EXTENSION_API_ONLY' => 'YES', 'SDKROOT' => 'iphoneos',
      'LD_RUNPATH_SEARCH_PATHS' => ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks'],
      'SWIFT_OPTIMIZATION_LEVEL' => mode == 'Debug' ? '-Onone' : '-O', 'ONLY_ACTIVE_ARCH' => mode == 'Debug' ? 'YES' : 'NO',
      'DEBUG_INFORMATION_FORMAT' => mode == 'Debug' ? 'dwarf' : 'dwarf-with-dsym',
    }
    c.build_settings['DEVELOPMENT_TEAM'] = team if team
    if widgets
      c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Shared/Group.entitlements'
    elsif flavor == '-Full'
      c.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Shared/Screen.entitlements'
    else
      c.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
    end
  end
end
project.save

# ---- one scheme per version, made from the original Runner scheme
dir = File.join(ROOT, 'Runner.xcodeproj/xcshareddata/xcschemes')
source = [File.join(dir, 'Runner.xcscheme'), File.join(dir, 'Lite.xcscheme')].find { |f| File.exist?(f) }
xml = File.read(source)
%w[Full Lite].each do |flavor|
  File.write(File.join(dir, "#{flavor}.xcscheme"), xml.gsub(/buildConfiguration = "(Debug|Release|Profile)(-\w+)?"/) { "buildConfiguration = \"#{$1}-#{flavor}\"" })
end

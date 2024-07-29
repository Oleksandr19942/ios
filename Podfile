# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'

target '2ndOpinion' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for 2ndOpinion

pod 'AWSMobileClient'
pod 'AWSAuthUI'
pod 'AWSUserPoolsSignIn'
pod 'AWSGoogleSignIn'
pod 'GoogleSignIn'
pod 'AWSAppSync'

end

post_install do |installer|
    installer.generated_projects.each do |project|
        project.targets.each do |target|
            target.build_configurations.each do |config|
                config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
            end
        end
    end
end

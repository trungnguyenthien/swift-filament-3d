#!/usr/bin/env ruby
# frozen_string_literal: true

require 'open3'
require 'fileutils'

def log_step(message)
  puts "\n\e[1;34m==>\e[0;1m #{message}\e[0m"
end

def log_success(message)
  puts "\e[1;32m✔ #{message}\e[0m"
end

def log_error(message)
  puts "\e[1;31m✘ #{message}\e[0m"
end

# 1. Check System Prerequisites
log_step("Checking system prerequisites...")

# Check Xcode / xcodebuild
if system("which xcodebuild > /dev/null 2>&1")
  xcode_version = `xcodebuild -version`.split("\n").first
  log_success("Xcode is installed: #{xcode_version}")
else
  log_error("Xcode command line tools are not installed. Please install Xcode.")
  exit 1
end

# Check Tuist
if system("which tuist > /dev/null 2>&1")
  tuist_version = `tuist version`.strip
  log_success("Tuist is installed: version #{tuist_version}")
else
  log_error("Tuist is not installed. Please install Tuist by running:")
  puts "\e[1;36mcurl -Ls https://install.tuist.io | bash\e[0m hoặc sử dụng Homebrew."
  exit 1
end

# 2. Download and Extract Filament SDK
filament_dir = "ThirdParty/Filament/filament"
log_step("Checking Google Filament SDK...")

if Dir.exist?(filament_dir)
  log_success("Google Filament SDK is already installed in '#{filament_dir}'")
else
  puts "Filament SDK not found. Setting up download..."
  
  FileUtils.mkdir_p("ThirdParty/Filament")
  download_url = "https://github.com/google/filament/releases/download/v1.71.4/filament-v1.71.4-ios.tgz"
  archive_path = "ThirdParty/filament-ios.tgz"
  
  log_step("Downloading Google Filament iOS SDK (v1.71.4)...")
  puts "Downloading from: #{download_url}"
  
  download_success = system("curl -L -o #{archive_path} #{download_url}")
  unless download_success
    log_error("Failed to download Filament SDK. Please check your internet connection.")
    exit 1
  end
  
  log_step("Extracting SDK archive...")
  extract_success = system("tar -xzf #{archive_path} -C ThirdParty/Filament")
  FileUtils.rm_f(archive_path)
  
  unless extract_success
    log_error("Failed to extract Filament SDK archive.")
    exit 1
  end
  
  log_success("Google Filament SDK installed successfully!")
end

# 3. Setup Project via Tuist
log_step("Initializing Tuist Project...")
if system("tuist generate")
  log_success("Tuist generated project workspace successfully!")
  puts "\n\e[1;32mChúc mừng! Môi trường dự án đã được thiết lập thành công!\e[0m"
  puts "Bạn có thể chạy dự án ngay bằng lệnh: \e[1;36m./build.rb\e[0m hoặc mở \e[1;36mSwiftFilament3D.xcworkspace\e[0m bằng Xcode."
else
  log_error("Failed to generate Tuist project workspace.")
  exit 1
end

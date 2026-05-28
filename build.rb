#!/usr/bin/env ruby
# frozen_string_literal: true

require 'open3'
require 'json'

def log_step(message)
  puts "\n\e[1;34m==>\e[0;1m #{message}\e[0m"
end

def log_success(message)
  puts "\e[1;32m✔ #{message}\e[0m"
end

def log_error(message)
  puts "\e[1;31m✘ #{message}\e[0m"
end

def run_command(command, error_message)
  puts "Running: #{command}"
  stdout, stderr, status = Open3.capture3(command)
  unless status.success?
    log_error(error_message)
    puts stderr
    exit 1
  end
  stdout
end

# 1. Tuist Clean & Generate
log_step("Cleaning Tuist cache...")
run_command("tuist clean", "Failed to clean Tuist cache.")
log_success("Tuist cache cleaned successfully.")

log_step("Generating Xcode project...")
run_command("tuist generate", "Failed to generate project with Tuist.")
log_success("Xcode project generated successfully.")

# 2. Find iPhone 17 Simulator
log_step("Locating iPhone 17 Simulator...")
devices_output = run_command("xcrun simctl list devices --json", "Failed to list simulator devices.")
devices_data = JSON.parse(devices_output)

target_device = nil
devices_data["devices"].each do |runtime, devices|
  devices.each do |device|
    if device["name"] == "iPhone 17" && device["isAvailable"]
      target_device = device
      break
    end
  end
  break if target_device
end

# Fallback to latest iPhone if iPhone 17 isn't found
if target_device.nil?
  log_step("iPhone 17 not found. Searching for latest iPhone fallback...")
  devices_data["devices"].reverse_each do |runtime, devices|
    devices.each do |device|
      if device["name"].include?("iPhone") && device["isAvailable"]
        target_device = device
        break
      end
    end
    break if target_device
  end
end

if target_device.nil?
  log_error("No available iPhone simulators found.")
  exit 1
end

device_udid = target_device["udid"]
device_name = target_device["name"]
device_state = target_device["state"]

log_success("Target Device: #{device_name} (UDID: #{device_udid})")

# 3. Boot & Open Simulator App
log_step("Opening Simulator application and booting device...")
system("open -a Simulator")
if device_state == "Shutdown"
  run_command("xcrun simctl boot #{device_udid}", "Failed to boot simulator #{device_name}.")
end
log_success("Simulator #{device_name} is booted and ready.")

# 4. Build application using xcodebuild
log_step("Building app for simulator...")
build_cmd = [
  "xcodebuild",
  "-workspace SwiftFilament3D.xcworkspace",
  "-scheme SwiftFilament3D",
  "-sdk iphonesimulator",
  "-destination 'platform=iOS Simulator,id=#{device_udid}'",
  "-derivedDataPath build/DerivedData",
  "build"
].join(" ")

run_command(build_cmd, "Failed to compile the iOS application.")
log_success("Application built successfully.")

# 5. Install app to simulator
log_step("Installing application onto the simulator...")
app_path = "build/DerivedData/Build/Products/Debug-iphonesimulator/SwiftFilament3D.app"
run_command("xcrun simctl install #{device_udid} #{app_path}", "Failed to install app on simulator.")
log_success("Application installed.")

# 6. Launch the application
log_step("Launching the application...")
bundle_id = "com.trungnguyen.swiftfilament3d"
run_command("xcrun simctl launch #{device_udid} #{bundle_id}", "Failed to launch the application.")
log_success("Application launched successfully! Enjoy Google Filament on your iOS Simulator!")

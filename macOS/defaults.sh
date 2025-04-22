#!/bin/zsh

defaults -currentHost write -g AppleFontSmoothing -int 0

defaults write -g ApplePressAndHoldEnabled -bool false
sudo defaults write /Library/Preferences/FeatureFlags/Domain/UIKit.plist emoji_enhancements -dict-add Enabled -bool false

defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

defaults write com.apple.Music AppleAccentColor -integer 0

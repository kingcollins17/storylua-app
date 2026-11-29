.DEFAULT_GOAL := help

.PHONY: help get clean gen watch icons splash branding analyze format test apk apk-debug appbundle ios

help: ## Show available make commands
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

get: ## Install dependencies (flutter pub get)
	flutter pub get

clean: ## Clean build artifacts and fetch dependencies
	flutter clean && flutter pub get

gen: ## Run build_runner code generation
	dart run build_runner build --delete-conflicting-outputs

watch: ## Run build_runner in watch mode
	dart run build_runner watch --delete-conflicting-outputs

icons: ## Generate app launcher icons
	dart run flutter_launcher_icons

splash: ## Generate native splash screens
	dart run flutter_native_splash:create

branding: icons splash ## Generate launcher icons and native splash screens

analyze: ## Run static analysis (flutter analyze)
	flutter analyze

format: ## Format Dart files (dart format .)
	dart format .

test: ## Run all Flutter tests
	flutter test

apk: ## Build release Android APK
	flutter build apk --release

apk-debug: ## Build debug Android APK
	flutter build apk --debug

appbundle: ## Build release Android App Bundle (.aab)
	flutter build appbundle --release

ios: ## Build release iOS app
	flutter build ios --release


.PHONY: clean build-android-appbundle-dev build-android-appbundle-prod build-android-apk-dev build-android-apk-prod build-ios-no-codesign build-ios-ipa build-linux build-windows build-macos pub-get format format-check test

BUILD_NUMBER = $(shell git rev-list --count HEAD)
RAW_VERSION ?= $(shell awk '/^version:/ {print $$2; exit}' pubspec.yaml)
IOS_BUILD_NAME ?= $(shell printf '%s' "$(RAW_VERSION)" | sed 's/^v//; s/[+-].*//' | awk -F. '{printf "%d.%d.%d", $$1+0, $$2+0, $$3+0}')
BUILD_ARGS = --no-tree-shake-icons

ifneq ($(SUPABASE_URL),)
BUILD_ARGS += --dart-define=SUPABASE_URL=$(SUPABASE_URL)
endif

ifneq ($(SUPABASE_ANON_KEY),)
BUILD_ARGS += --dart-define=SUPABASE_ANON_KEY=$(SUPABASE_ANON_KEY)
endif

clean:
	flutter clean

build-android-appbundle-dev:
	flutter build appbundle --flavor dev --build-number=$(BUILD_NUMBER) $(BUILD_ARGS)

build-android-appbundle-prod:
	flutter build appbundle --flavor prod --build-number=$(BUILD_NUMBER) $(BUILD_ARGS)

build-android-apk-dev:
	flutter build apk --flavor dev --build-number=$(BUILD_NUMBER) $(BUILD_ARGS)

build-android-apk-prod:
	flutter build apk --flavor prod --build-number=$(BUILD_NUMBER) $(BUILD_ARGS)

build-ios-no-codesign:
	flutter build ios --release --no-codesign --build-name=$(IOS_BUILD_NAME) --build-number=$(BUILD_NUMBER) $(BUILD_ARGS)

build-ios-ipa:
	flutter build ipa --release --build-name=$(IOS_BUILD_NAME) --build-number=$(BUILD_NUMBER) $(if $(EXPORT_OPTIONS_PLIST),--export-options-plist=$(EXPORT_OPTIONS_PLIST),) $(BUILD_ARGS)

build-linux:
	flutter config --enable-linux-desktop
	@if [ ! -d linux ]; then flutter create --platforms=linux .; fi
	bash tools/patch_linux_wpe.sh linux/CMakeLists.txt
	flutter build linux --release $(BUILD_ARGS)

build-windows:
	flutter create --platforms=windows .
	flutter build windows --release $(BUILD_ARGS)

build-macos:
	flutter create --platforms=macos .
	flutter build macos --release $(BUILD_ARGS)

pub-get:
	flutter pub get

format: pub-get
	dart format .

format-check: pub-get
	dart format --set-exit-if-changed .

test: pub-get
	flutter test

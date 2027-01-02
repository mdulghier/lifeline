CONTENTS := Lifeline.app/Contents
BINARY := $(CONTENTS)/MacOS/lifeline
SIGN_IDENTITY ?= -

.PHONY: app check verify
app: lifeline assets/Info.plist assets/Lifeline.icns
	mkdir -p "$(CONTENTS)/MacOS" "$(CONTENTS)/Resources"
	install -m 755 lifeline "$(BINARY)"
	install -m 644 assets/Lifeline.icns "$(CONTENTS)/Resources/Lifeline.icns"
	install -m 644 assets/Info.plist "$(CONTENTS)/Info.plist"
	codesign --force --sign "$(SIGN_IDENTITY)" Lifeline.app
	$(MAKE) verify

lifeline: package.blood package.lock $(wildcard src/*.blood) Makefile
	blood build --release -o $@

verify:
	plutil -lint "$(CONTENTS)/Info.plist"
	test "$$(plutil -extract CFBundleIconFile raw "$(CONTENTS)/Info.plist")" = Lifeline.icns
	cmp assets/Lifeline.icns "$(CONTENTS)/Resources/Lifeline.icns"
	codesign --verify --strict Lifeline.app
	"$(BINARY)" --help >/dev/null

check:
	blood check
	blood test
	blood lint --dead
	/bin/bash ios/build.sh check

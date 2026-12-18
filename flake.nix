{
  description = "ErgoDox EZ firmware";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    qmk_firmware = {
      url = "git+https://github.com/zsa/qmk_firmware?ref=firmware25&rev=677f1bb8272a2ae591e95acde14afbc52b7c42fb&submodules=1";
      flake = false;
    };
  };

  outputs = { nixpkgs, qmk_firmware, ... }:
    let
      keyboard = "zsa/ergodox_ez/m32u4/base";
      keymap = "cld";
      keymapDir = "keyboards/zsa/ergodox_ez/keymaps/${keymap}";
      systems = [ "aarch64-darwin" "x86_64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs:
        let
          keymapSrc = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions [
              ./config.h
              ./keymap.c
              ./keymap.json
              ./rules.mk
              ./windows.h
            ];
          };

          firmware = pkgs.stdenvNoCC.mkDerivation {
            name = "ergodox-${keymap}-firmware";
            src = qmk_firmware;
            nativeBuildInputs = [ pkgs.qmk ];

            postPatch = ''
              patchShebangs util
              cp -r ${keymapSrc} ${keymapDir}
              chmod -R u+w ${keymapDir}
            '';

            buildPhase = ''
              runHook preBuild
              export HOME=$TMPDIR
              make ${keyboard}:${keymap} SKIP_GIT=yes SKIP_VERSION=yes ALLOW_WARNINGS=yes
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              install -Dm644 -t $out *.hex
              runHook postInstall
            '';
          };

          # nixpkgs builds the Linux libusb backend everywhere. On macOS the HID
          # driver owns HalfKay and libusb cannot detach it, so use IOKit.
          # IOKit mode opens every HID device, which fails with exclusive access
          # while Karabiner-Elements holds the keyboards, so match only PJRC's
          # vendor ID.
          teensyLoader = pkgs.teensy-loader-cli.overrideAttrs (pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            makeFlags = [ "OS=MACOSX" "SDK=$(SDKROOT)" ];
            buildInputs = [ ];
            postPatch = ''
              substituteInPlace teensy_loader_cli.c --replace-fail \
                '	IOHIDManagerSetDeviceMatching(hid_manager, dict);' \
                '	{ int vid = 0x16C0; CFNumberRef v = CFNumberCreate(kCFAllocatorDefault, kCFNumberIntType, &vid);
              	  CFDictionarySetValue(dict, CFSTR(kIOHIDVendorIDKey), v); CFRelease(v); }
              	IOHIDManagerSetDeviceMatching(hid_manager, dict);'
            '';
          });
        in
        {
          default = firmware;

          flash = pkgs.writeShellApplication {
            name = "flash";
            runtimeInputs = [ teensyLoader ];
            text = ''
              echo "Waiting for the bootloader: hold the key beside Rec1 for one second."
              teensy-loader-cli --mcu=atmega32u4 -w -v ${firmware}/*.hex
            '';
          };
        });
    };
}

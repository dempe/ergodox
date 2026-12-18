HEX := build/zsa_ergodox_ez_m32u4_base_cld.hex

.PHONY: build flash clean

build:
	nix build -L --out-link build/result
	install -m 644 build/result/$(notdir $(HEX)) $(HEX)
	@echo "Built $(HEX)"

flash: build
	nix run .#flash

clean:
	rm -rf build

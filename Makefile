HEX := zsa_ergodox_ez_m32u4_base_cld.hex

.PHONY: build clean

build:
	nix build -L --out-link .build/result
	install -m 644 .build/result/$(HEX) $(HEX)
	@echo "Built $(HEX)"

clean:
	rm -rf .build $(HEX)

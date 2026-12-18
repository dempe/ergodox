#pragma once

// Layer 5 is transparent for letters. Gate on its toggle, not the key's source layer.
static bool windows_active;

#define WIN_CTRL(k) &(const key_override_t){ \
    .trigger = (k), .trigger_mods = MOD_BIT(KC_LALT), \
    .suppressed_mods = MOD_BIT(KC_LALT), \
    .negative_mod_mask = MOD_MASK_CTRL | MOD_MASK_GUI | MOD_BIT(KC_RALT), \
    .layers = (layer_state_t)~0u, .enabled = &windows_active, \
    .options = ko_option_activation_trigger_down | ko_option_no_reregister_trigger, \
    .replacement = LCTL(k) }

const key_override_t *key_overrides[] = {
    WIN_CTRL(KC_A), WIN_CTRL(KC_C), WIN_CTRL(KC_F), WIN_CTRL(KC_K), WIN_CTRL(KC_L),
    WIN_CTRL(KC_N), WIN_CTRL(KC_O), WIN_CTRL(KC_P), WIN_CTRL(KC_R),
    WIN_CTRL(KC_S), WIN_CTRL(KC_T), WIN_CTRL(KC_V), WIN_CTRL(KC_W),
    WIN_CTRL(KC_X), WIN_CTRL(KC_Z),
};
#undef WIN_CTRL

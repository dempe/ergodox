# ErgoDox EZ Base • yPo7P / Qz0ADD

Flash ErgoDox-Base-Windows.hex with ZSA Keymapp using its local firmware option. To undo, flash the original Oryx HEX inside rollback. Both target zsa/ergodox_ez/m32u4/base. The original MD5 matched the export.

Toggle Windows mode with the existing layer 5 toggle. Hold Left Alt and tap A C F L N O P R S T V W X or Z to send Ctrl plus the letter. Shift carries through, so Shift+Alt+T sends Ctrl+Shift+T. Ctrl, GUI or Right Alt held alongside Left Alt bypasses these overrides. Native Left Alt menu commands for mapped letters are displaced. Tab, Q, Space, arrows and Backspace retain their existing actions. The Mac layer has no overrides.

Test in a disposable document. Try select all and copy, then hold Left Alt, tap Tab several times and release Alt to select. Test Shift with Tab too. Toggle layer 5 off and verify Mac Option behaves as before. Hardware behavior has not been tested.

## Rebuild

Use ZSA's qmk_firmware at 677f1bb8272a2ae591e95acde14afbc52b7c42fb with its submodules. Copy tiger into keyboards/zsa/ergodox_ez/m32u4/keymaps/ and run

    qmk compile -kb zsa/ergodox_ez/m32u4/base -km tiger

Edit tiger/windows.h to adjust the letters. Future Oryx exports omit custom edits. Keep windows.h, KEY_OVERRIDE_ENABLE in rules.mk, the include and windows_active assignment in keymap.c. Adjust the bit index if Windows moves from layer 5.

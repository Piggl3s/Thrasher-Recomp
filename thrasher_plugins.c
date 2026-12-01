/*
 * Thrasher: Skate and Destroy - title-owned mod plugins.
 *
 * thrasher.widescreen: when the "Widescreen (16:9)" mod feature is enabled in
 * the launcher's Mods page, select a fixed 16:9 display aspect before the
 * window is created. With the feature off the game keeps the original 4:3.
 *
 * Gameplay frames are recognised through [widescreen] gte_game_mode in
 * game.toml (the framework counts projected 3D vertices); no game-specific
 * addresses are used. EXPERIMENTAL.
 */
#include "mod_plugins.h"

static void thrasher_widescreen_activate(void)
{
    (void)psx_mod_set_fixed_display_aspect(16, 9);
}

__attribute__((constructor)) static void thrasher_plugins_register(void)
{
    (void)psx_mod_register_activation_plugin("thrasher.widescreen",
                                             thrasher_widescreen_activate);
}

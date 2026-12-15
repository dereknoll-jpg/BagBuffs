# Updating BagBuffs

Version 1.0.0-rc.8 is a standalone addon. Install only the BagBuffs folder from the addon ZIP into World of Warcraft/_forever_/Interface/AddOns. There are no required companion addons.

Existing BagBuffs character saves use the same BagBuffsDB variable. Layouts, scale, screen position, manual slots, sorting choice, category filters, favorites, hidden/included items, highlights, appearance and item keys remain intact.

## Remove the retired import entries

Earlier BagBuffs downloads included two import components. If they remain from the old package, remove only those BagBuffs components from Interface/AddOns:

- Folder SatchelSense: displayed as BagBuffs - SatchelSense Settings Import.
- Folder PocketBuffs: displayed as BagBuffs - Settings Import.

Restart WoW after removing them so the addon list refreshes. Only BagBuffs needs to be enabled. Do not edit, move or delete files under WTF. The local installer backs up recognized old import folders instead of deleting them, and leaves unrelated addons alone.

Automatic profile import from SatchelSense/PocketBuffs has been retired. Characters that have never used BagBuffs start with its defaults. Existing BagBuffs profiles are not reset, and small internal aliases preserve older native slot-key targets without creating extra addon entries.

Use /bagbuffs, /bb or /bagbuff for settings. Previous slash aliases remain available.

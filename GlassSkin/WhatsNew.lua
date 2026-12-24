-- What's new, shown in the What's new window. Made from CHANGELOG.md by tools\make_whatsnew.ps1: do not edit by hand.
local ADDON, ns = ...
ns.NewsData = {
    { version = "0.1.8", changes = {
        "The minimap ring no longer turns into a solid circle on a small or scaled map.",
        "No more reading text the game keeps hidden while skinning windows.",
    } },
    { version = "0.1.7", changes = {
        "The zone name and clock above the minimap are on a glass plate, in place of the gold-edged box.",
    } },
    { version = "0.1.6", changes = {
        "The buffs and debuffs at the top of the screen are in glass. Debuffs keep their coloured edge.",
        "The game menu and other windows no longer show their old look for a moment before the glass goes on.",
    } },
    { version = "0.1.5", changes = {
        "The minimap gets a thin ring in your accent colour in place of the bronze one, with its own box in the options.",
        "The Legacy window is in glass.",
        "Tabs have a solid dark body and bright words, so they can be read over the game world.",
        "The leftover parchment in the mail windows is gone.",
        "With Gabby installed, no empty panel is left on the screen where the chat typing box was.",
        "No more tripping over text the game hides from addons while lightening the words in your windows.",
    } },
    { version = "0.1.4", changes = {
        "Fully restart the game after updating (this version adds a new file).",
        "One What's new window for all of my addons. After an update it opens by itself and lists every addon you have installed, each with its logo. Open it any time with /glass new.",
        "A shout out to the guild Leave it to Cleaver.",
    } },
    { version = "0.1.3", changes = {
        "FIXED: a thin strip of brown parchment no longer stays on the side of opened letters and books.",
    } },
    { version = "0.1.2", changes = {
        "Fully restart the game after updating (this version adds a new file).",
        "After an update, what changed is shown in chat, once.",
    } },
    { version = "0.1.1", changes = {
        "Quests ready to hand in have green names in the quest log, gray ones too. This works with the quest log skin on or off.",
        "Black text on gray when handing in some quests.",
    } },
}

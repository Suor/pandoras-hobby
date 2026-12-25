// mode: campaign
// mods: mod_pandoras_hobby@.. mod_pandoras_followers
// mods: mod_hackflows_translations@../../../mods/translations mod_rosetta@../../../rosetta
// needs: ui

local button = ".world-campfire-screen .l-hire-button .ui-control";

local shown = @(t, module) t.untilJs("Screens.WorldCampfireScreen." + module + ".isVisible()");
local label = @(t) t.js("$('" + button + " .label').text()");
local tooltipShown = @(t) t.untilJs("$('.tooltip-module').hasClass('display-block')");
local tooltip = @(t) t.js("$('.tooltip-module').find('.title, .description')"
    + ".map(function () { return $(this).text(); }).get()");

test("the Upgrade button's tooltip tells of learning a skill", function (t) {
    ::Rosetta.activate("ru");
    local steward = ::new("scripts/retinue/pandora_followers/steward_00_follower");
    ::World.Retinue.setFollower(steward.getArchetype(), steward);
    ::World.State.topbar_options_module_onPerksButtonClicked();
    yield shown(t, "mMainDialogModule");
    ::World.State.m.CampfireScreen.PH_onSlotClicked(steward.getArchetype());
    yield shown(t, "mHireDialogModule");
    t.hover(button);
    yield tooltipShown(t);
    t.eq([label(t), tooltip(t)], ["Upgrade", ["Выучить умение"]]);
});

test("the Hire button keeps its own tooltip after an upgrade dialog", function (t) {
    local steward = ::new("scripts/retinue/pandora_followers/steward_00_follower");
    ::World.Retinue.setFollower(steward.getArchetype(), steward);
    ::World.State.topbar_options_module_onPerksButtonClicked();
    local screen = ::World.State.m.CampfireScreen;
    yield shown(t, "mMainDialogModule");
    screen.PH_onSlotClicked(steward.getArchetype());
    yield shown(t, "mHireDialogModule");
    screen.onModuleClosed();
    yield shown(t, "mMainDialogModule");
    screen.PH_onSlotClicked(::PandorasHobby.Follower.Archetype.Ranger);
    yield shown(t, "mHireDialogModule");
    t.hover(button);
    yield tooltipShown(t);
    t.eq([label(t), tooltip(t)],
        ["Hire", ["Hire Recruit", "Hire the selected recruit and have him join your roster."]]);
});

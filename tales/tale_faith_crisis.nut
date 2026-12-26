// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_pandoras_hobby@dev

// Davkul's potion and the Barbarian King's one together split a brother's faith.

local CRISIS = "trait.ph_faith_crisis";

local function drink(_bro, _potion) {
    ::new("scripts/items/special/ph_" + _potion + "_potion_item").onUse(_bro);
}
local function crises(_bro) {
    return _bro.getSkills().query(::Const.SkillType.PermanentInjury)
        .filter(@(_, s) s.getID() == CRISIS).map(@(s) s.getName());
}

test("the king's potion, then the cultist one bring a crisis of faith", function (t) {
    local bro = ::Tales.hire("farmhand_background");
    drink(bro, "barb_king");
    t.eq(crises(bro), [], "after the king's potion alone");
    drink(bro, "cultist");
    t.eq(crises(bro), ["Crisis of Faith"], "after both");
    t.eq(bro.getSkills().getSkillByID(CRISIS).getTooltip()[0].text, "Crisis of Faith", "tooltip");
});

test("the king's potion brings a cultist a crisis of faith", function (t) {
    local bro = ::Tales.hire("cultist_background");
    drink(bro, "barb_king");
    t.eq(crises(bro), ["Crisis of Faith"], "crises");
    t.eq(bro.getSkills().hasSkill("effects.ph_barb_king_potion"), true, "the potion works");
});

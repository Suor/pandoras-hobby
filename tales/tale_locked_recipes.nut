// mode: campaign
// mods: mod_pandoras_hobby@.. mod_pandoras_followers mod_hackflows_translations@../../../mods/translations

local function texts(_item)
{
    local ret = [];
    foreach (entry in _item.getTooltip())
        if (entry.id == 50 && "children" in entry)
            foreach (c in entry.children) ret.push(c.text);
    return ret;
}

test("a locked recipe tells the training that unlocks it", function (t) {
    local lines = texts(::new("scripts/items/misc/ph_skele_skull_item"));
    t.probe("lines", lines);
    local needs = lines.filter(@(_, s) s.find("Needs training") != null);
    t.eq(needs, [
        "Needs training: Advaned Smithing (Steward)",
        "Needs training: Advaned Smithing (Steward)",
        "Needs training: Flesh & Insight (Healer)",
    ]);
});

test("an unlocked recipe tells nothing", function (t) {
    local steward = ::new("scripts/retinue/pandora_followers/steward_22_follower");
    ::World.Retinue.setFollower(steward.getArchetype(), steward);
    local lines = texts(::new("scripts/items/misc/ph_skele_skull_item"));
    local needs = lines.filter(@(_, s) s.find("Needs training") != null);
    t.eq(needs, ["Needs training: Flesh & Insight (Healer)"]);
});

test("the training line is translated", function (t) {
    ::Rosetta.activate("ru");
    t.eq(::Rosetta.translate("Needs training: Advaned Smithing (Steward)"),
        "Нужно обучение: «Кузнечное мастерство» (Управляющий)");
});

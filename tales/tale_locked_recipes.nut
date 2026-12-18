// mode: campaign
// mods: mod_pandoras_hobby@.. mod_pandoras_followers mod_hackflows_translations@../../../mods/translations

local tagRe = regexp(@"\[/?\d+(=\d+)?\]");
local function texts(_item)
{
    local ret = [];
    foreach (entry in _item.getTooltip())
        if (entry.id == 50 && "children" in entry)
            foreach (c in entry.children)
            {
                local s = c.text, m;
                while (m = tagRe.search(s)) s = s.slice(0, m.begin) + s.slice(m.end);
                ret.push(s);
            }
    return ret;
}

test("locked recipes are grouped under the training that unlocks them", function (t) {
    t.eq(texts(::new("scripts/items/misc/ph_skele_skull_item")), [
        "Advaned Smithing (Steward):",
        "Ancient Necromancer's Talisman",
        "Cursed Crystal Skull",
        " ",
        "Flesh & Insight (Healer):",
        "Dastard's Valor",
    ]);
});

test("an unlocked recipe tells nothing", function (t) {
    local steward = ::new("scripts/retinue/pandora_followers/steward_22_follower");
    ::World.Retinue.setFollower(steward.getArchetype(), steward);
    local lines = texts(::new("scripts/items/misc/ph_skele_skull_item"));
    local needs = lines.filter(@(_, s) s.find(":") != null);
    t.eq(needs, ["Flesh & Insight (Healer):"]);
});

test("the training line is translated", function (t) {
    ::Rosetta.activate("ru");
    t.eq(::Rosetta.translate("Advaned Smithing (Steward):"),
        "Кузнечное мастерство (Обозный):");
});

test("a craftable is locked by the recipes with its exact name and this item", function (t) {
    t.eq(texts(::new("scripts/items/misc/acidic_saliva_item")), [
        "Smoke Pot (x2)",
        " ",
        "Uncommon Potion Recipes (Healer):",
        "Acid Flask",
        "Fire Pot",
        " ",
        "Advanced Potions (Healer):",
        "Ancient Amber",
        "Potion of Oblivion",
        "Thick White Fur",
        " ",
        "101 Ways to Make Snake Oil (Healer):",
        "Snake Oil",
    ]);
});

// mode: campaign
// mods: mod_pandoras_hobby@.. mod_pandoras_followers mod_hackflows_translations@../../../mods/translations mod_rosetta@../../../rosetta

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

test("a follower card in the hire dialog is translated", function (t) {
    ::Rosetta.activate("ru");
    local dialog = ::new("scripts/ui/screens/world/modules/world_campfire_screen/campfire_hire_dialog_module");
    dialog.m.Parent = {queryAssetsInformation = @() null};
    dialog.m.CurrentSlot = 3;
    local card = null;
    foreach (f in dialog.queryHireInformation().Roster)
        if (f.ID == "follower.ph_steward_00") card = f;
    t.eq([card.Name, card.Description, card.Effects, card.Requirements], [
        "Пескарь (Обозный: ур. 1) R1",
        "Юный рыбачок, умеющий обращаться с сетями. А ещё он придумал сеть нового вида.",
        ["Каждый день чинит 1 порванную сеть в обозе (расходует боеприпасы/инструменты)",
         "Изучено умений: 1, свободных очков умений: 0"],
        [{IsSatisfied = false, Text = "Отплыть из порта 0/5 раз [+500]"}],
    ]);
});

test("a trainer card in the upgrade dialog is translated", function (t) {
    ::Rosetta.activate("ru");
    local steward = ::new("scripts/retinue/pandora_followers/steward_00_follower");
    ::World.Retinue.setFollower(steward.getArchetype(), steward);
    local dialog = ::new("scripts/ui/screens/world/modules/world_campfire_screen/campfire_hire_dialog_module");
    dialog.m.Parent = {queryAssetsInformation = @() null};
    dialog.m.CurrentSlot = steward.getArchetype();
    t.eq(dialog.PH_queryUpgradeInformation().Roster.map(@(f) f.Name), [
        "Запасай и выживай", "Котлы и котелки", "Искусство запасов", "Продвинутое накопительство",
        "Копить, как дракон", "Не оставлять следов", "Шарпальщик поля боя", "Страсть к подбиранию",
        "Искусство починки снаряжения", "Кузнечное мастерство", "Инструмента нет",
    ]);
});

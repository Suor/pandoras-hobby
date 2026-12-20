// mode: campaign
// mods: mod_pandoras_hobby@.. mod_pandoras_followers

test("a named upgrade's random name has no unfilled placeholders", function (t) {
    local item = ::new(
        "scripts/items/armor_upgrades/named/ph_named_light_padding_replacement_upgrade");
    local raw = [];
    for (local i = 0; i < 300; i++)
    {
        local name = item.createRandomName();
        if (name.find("%") != null) raw.push(name);
    }
    t.eq(raw, []);
});

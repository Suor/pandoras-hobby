::PandorasHobby.PH_MissingSkills <- null;

// Reforged shows a craftable once by name: it is locked only if no recipe with that name and this item is open
local function trainingLines(_text, _id)
{
    local missing = [];
    foreach (b in ::World.State.m.Crafting.m.Blueprints)
    {
        if (_text.find("]" + b.getName() + "[") == null) continue;
        local uses = false;
        foreach (c in b.m.PreviewComponents) if (c.Instance.getID() == _id) uses = true;
        if (!uses) continue;

        ::PandorasHobby.PH_MissingSkills = [];
        local qualified = b.isQualified();
        local m = ::PandorasHobby.PH_MissingSkills;
        ::PandorasHobby.PH_MissingSkills = null;
        if (qualified) return [];
        missing.extend(m);
    }

    local ret = [];
    foreach (t in ::World.Retinue.PH_getTrainingsFor(missing))
    {
        local s = t.Name + " (" + ::PandorasHobby.Follower.ArchetypeStrings[t.Archetype] + "):";
        if (ret.find(s) == null) ret.push(s);
    }
    return ret;
}

// Reforged lists the recipes an item goes into, locked ones too: group those under the training that unlocks them
::PandorasHobby.MH.hookTree("scripts/items/item", function(q) {
    q.getTooltip = @(__original) function()
    {
        local ret = __original();
        if (!("State" in ::World) || ::MSU.isNull(::World.State)) return ret;

        local hint = null;
        foreach (entry in ret)
            if (entry.id == 50 && entry.type == "hint" && "children" in entry) hint = entry;
        if (hint == null) return ret;

        local id = this.getID(), open = [], groups = [];
        foreach (child in hint.children)
        {
            local needs = trainingLines(child.text, id);
            if (needs.len() == 0) { open.push(child); continue; }

            local key = needs.reduce(@(a, b) a + "\n" + b), group = null;
            foreach (g in groups) if (g.key == key) group = g;
            if (group == null)
            {
                group = {key = key, children = needs.map(@(s) {
                    id = 10, type = "text", icon = "ui/icons/locked_small.png", text = s
                })};
                groups.push(group);
            }
            group.children.push(child);
        }
        foreach (g in groups)
        {
            if (open.len() != 0) open.push({id = 10, type = "text", text = " "});
            open.extend(g.children);
        }
        hint.children = open;
        return ret;
    }
});

::PandorasHobby.PH_MissingSkills <- null;

// Reforged lists the recipes an item goes into, locked ones too: tell what training unlocks those
::PandorasHobby.MH.hookTree("scripts/items/item", function(q) {
    q.getTooltip = @(__original) function()
    {
        local ret = __original();
        if (!("State" in ::World) || ::MSU.isNull(::World.State)) return ret;

        local hint = null;
        foreach (entry in ret)
            if (entry.id == 50 && entry.type == "hint" && "children" in entry) hint = entry;
        if (hint == null) return ret;

        local children = [];
        foreach (child in hint.children)
        {
            children.push(child);
            foreach (b in ::World.State.m.Crafting.m.Blueprints)
            {
                if (child.text.find(b.getName()) == null) continue;
                ::PandorasHobby.PH_MissingSkills = [];
                local qualified = b.isQualified();
                local missing = ::PandorasHobby.PH_MissingSkills;
                ::PandorasHobby.PH_MissingSkills = null;
                if (qualified) break;

                foreach (t in ::World.Retinue.PH_getTrainingsFor(missing))
                    children.push({
                        id = 10, type = "text", icon = "ui/icons/warning.png",
                        text = "Needs training: " + t.Name + " ("
                            + ::PandorasHobby.Follower.ArchetypeStrings[t.Archetype] + ")"
                    });
                break;
            }
        }
        hint.children = children;
        return ret;
    }
});

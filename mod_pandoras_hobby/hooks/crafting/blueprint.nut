::PandorasHobby.MH.hook("scripts/crafting/blueprint", function(q) {
    
    //add a new type field
    q.m.PH_Type  <- ::PandorasHobby.Blueprint.Type.Misc;

    // A dog in armor counts as the dog: the ingredient becomes whichever of them the stash has
    q.PH_acceptArmoredDogs <- function()
    {
        local armored = {
            "accessory.wardog": ["armored_wardog_item", "heavily_armored_wardog_item"],
            "accessory.warhound": ["armored_warhound_item", "heavily_armored_warhound_item"]
        };
        foreach (c in this.m.PreviewComponents)
        {
            local id = c.Instance.getID();
            if (!(id in armored)) continue;
            c.PH_Variants <- [c.Instance];
            foreach (name in armored[id])
                c.PH_Variants.push(::new("scripts/items/accessory/" + name));
        }
    }

    q.PH_pickVariants <- function()
    {
        local stash = ::World.Assets.getStash();
        foreach (c in this.m.PreviewComponents)
        {
            if (!("PH_Variants" in c)) continue;
            c.Instance = c.PH_Variants[0];
            foreach (v in c.PH_Variants)
                if (stash.getItemByID(v.getID()) != null) { c.Instance = v; break; }
        }
    }

    q.isCraftable = @(__original) function()
    {
        this.PH_pickVariants();
        return __original();
    }

    q.getIngredients = @(__original) function()
    {
        this.PH_pickVariants();
        return __original();
    }

    //hook the crafting method to include new stat tracking for types
    q.craft = @(__original) function()
    {
        this.PH_pickVariants();
        __original();

        if(this.m.PH_Type == ::PandorasHobby.Blueprint.Type.Misc) return;

        switch(this.m.PH_Type)
        {
            case ::PandorasHobby.Blueprint.Type.SnakeOil:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_SnakeOil");
            break;
            case ::PandorasHobby.Blueprint.Type.Alchemy:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Alchemy");
            break;

            case ::PandorasHobby.Blueprint.Type.Equip:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Equips");
            break;
            case ::PandorasHobby.Blueprint.Type.Upgrade:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Upgrades");
            break;

            case ::PandorasHobby.Blueprint.Type.Medicine:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Medicine");
            break;

            case ::PandorasHobby.Blueprint.Type.Anatomist:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Anatomist");
            break;
            case ::PandorasHobby.Blueprint.Type.Cultist:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Cultist");
            break;

            case ::PandorasHobby.Blueprint.Type.Food:
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Food");
            break;
        };     
    }

    q.create = @(__original) function()
    {
        __original();

        if (this.m.ID.find("upgrade") != null)
        {
            //this will include all armor attachments and dog armor
            this.m.PH_Type = ::PandorasHobby.Blueprint.Type.Upgrade;
        }
        else if (this.m.ID.find("shield") != null || this.m.ID.find("trophy") != null)
        {
            //all shields & trophy necklaces
            this.m.PH_Type = ::PandorasHobby.Blueprint.Type.Equip;
        }
        else if (this.m.ID.find("potion") != null || this.m.ID.find("elixir") != null || this.m.ID.find("flask") != null || this.m.ID.find("pot") != null)
        {
            //all the buff potions (lionheart, night owl, etc)
            //also all the pots and flasks (fire, smoke, etc)
            this.m.PH_Type = ::PandorasHobby.Blueprint.Type.Alchemy;
        }
    }
});

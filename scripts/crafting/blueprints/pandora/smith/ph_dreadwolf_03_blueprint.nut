this.ph_dreadwolf_03_blueprint <- this.inherit("scripts/crafting/blueprint", {
	m = {},
	function create()
	{
		this.blueprint.create();
		this.m.ID = "blueprint.ph_dreadwolf_03";
		this.m.PH_Type = ::PandorasHobby.Blueprint.Type.Equip;
		this.m.PreviewCraftable = this.new("scripts/items/accessory/ph_dreadwolf_item");
		this.m.Cost = 1000;
		local ingredients = [			
			{
				Script = "scripts/items/accessory/warhound_item",
				Num = 1
			},
			{
				Script = "scripts/items/misc/ph_hyena_gland_item",
				Num = 1
			},			
			{
				Script = "scripts/items/loot/growth_pearls_item",
				Num = 1
			}
		];
		this.init(ingredients);
		this.PH_acceptArmoredDogs();
	}

	function onCraft( _stash )
	{
		_stash.add(this.new("scripts/items/accessory/ph_dreadwolf_item"));
	}

	function isCraftable()
	{
		if(!::World.Retinue.PH_HasFollowerTypeWithSkill(::PandorasHobby.Follower.Archetype.Healer, ::PandorasHobby.Follower.Skill.Alch_Potions_2))
		{
			return false;
		}
		if(!::World.Retinue.PH_HasFollowerTypeWithSkill(::PandorasHobby.Follower.Archetype.Steward, ::PandorasHobby.Follower.Skill.Smith_Recipes))
		{
			return false;
		}
		return this.blueprint.isCraftable();
	}

	function isQualified()
	{
		if(!::World.Retinue.PH_HasFollowerTypeWithSkill(::PandorasHobby.Follower.Archetype.Healer, ::PandorasHobby.Follower.Skill.Alch_Potions_2))
		{
			return false;
		}
		if(!::World.Retinue.PH_HasFollowerTypeWithSkill(::PandorasHobby.Follower.Archetype.Steward, ::PandorasHobby.Follower.Skill.Smith_Recipes))
		{
			return false;
		}
		return this.blueprint.isQualified();
	}

});


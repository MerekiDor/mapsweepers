--[[
	Map Sweepers - Co-op NPC Shooter Gamemode for Garry's Mod by "Octantis Addons" (consisting of MerekiDor & JonahSoldier)
    Copyright (C) 2025-2026 MerekiDor

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <https://www.gnu.org/licenses/>.

	See the full GNU GPL v3 in the LICENSE file.
	Contact E-Mail: merekidorian@gmail.com
--]]

-- Gun Stats {{{
	jcms.default_weapons_datas = {
		--HL2
		weapon_stunstick = {
			Slot = 0,
			Spawnable = false,
			ClassName = "weapon_stunstick",
			PrintName = "#weapon_stunstick",
			WorldModel = "models/weapons/c_stunstick.mdl",
			Primary = { Ammo = false, Damage = 25, RPM = 60, ClipSize = -1, Cone = 0 }
		},

		weapon_physcannon = {
			Slot = 0,
			Spawnable = false,
			ClassName = "weapon_physcannon",
			PrintName = "#weapon_physcannon",
			WorldModel = "models/weapons/w_physics.mdl",
			Primary = { Ammo = false, Damage = 1, RPM = 1.5*60, ClipSize = -1, Cone = 0 }
		},

		weapon_pistol = {
			Slot = 1,
			Spawnable = true,
			ClassName = "weapon_pistol",
			PrintName = "#weapon_pistol",
			WorldModel = "models/weapons/w_pistol.mdl",
			Primary = { Ammo = "Pistol", Damage = 11, RPM = 550, ClipSize = 18, Cone = math.rad(0.8) }
		},

		weapon_smg1 = {
			Slot = 2,
			Spawnable = true,
			ClassName = "weapon_smg1",
			PrintName = "#weapon_smg1",
			WorldModel = "models/weapons/w_smg1.mdl",
			Primary = { Ammo = "SMG1", Damage = 9, RPM = 800, ClipSize = 45, Cone = math.rad(1.5) }
		},

		weapon_357 = {
			Slot = 1,
			Spawnable = true,
			ClassName = "weapon_357",
			PrintName = "#weapon_357",
			WorldModel = "models/weapons/w_357.mdl",
			Primary = { Ammo = "357", Damage = 93, RPM = 80, ClipSize = 6, Cone = 0 }
		},

		weapon_ar2 = {
			Slot = 2,
			Spawnable = true,
			ClassName = "weapon_ar2",
			PrintName = "#weapon_ar2",
			WorldModel = "models/weapons/w_irifle.mdl",
			Primary = { Ammo = "AR2", Damage = 18, RPM = 600, ClipSize = 30, Cone = math.rad(0.8) }
		},

		weapon_shotgun = {
			Slot = 3,
			Spawnable = true,
			ClassName = "weapon_shotgun",
			PrintName = "#weapon_shotgun",
			WorldModel = "models/weapons/w_shotgun.mdl",
			Primary = { Ammo = "Buckshot", Damage = 23, RPM = 80, ClipSize = 6, Cone = math.rad(2.5), NumShots = 7 }
		},

		weapon_rpg = {
			Slot = 4,
			Spawnable = true,
			ClassName = "weapon_rpg",
			PrintName = "#weapon_rpg",
			WorldModel = "models/weapons/w_rocket_launcher.mdl",
			Primary = { Ammo = "RPG_Round", Damage = 265, RPM = 34, ClipSize = 1, Cone = 0 }
		},

		weapon_frag = {
			Slot = 4,
			Spawnable = true,
			ClassName = "weapon_frag",
			PrintName = "#weapon_frag",
			WorldModel = "models/weapons/w_grenade.mdl",
			Primary = { Ammo = "Grenade", Damage = 125, RPM = 30, ClipSize = 1, Cone = 0 }
		},

		weapon_crossbow = {
			Slot = 3,
			Spawnable = true,
			ClassName = "weapon_crossbow",
			PrintName = "#weapon_crossbow",
			WorldModel = "models/weapons/w_crossbow.mdl",
			Primary = { Ammo = "XBowBolt", Damage = 187, RPM = 31, ClipSize = 1, Cone = 0 }
		}

		--HL1 Weapons
		--TODO:
	}

	jcms.weapon_HL2Prices = {	--Calculated by agonisingly going through and recording their stats, then putting them through the cost calc.
		weapon_pistol = 475,
		weapon_smg1 = 840,
		weapon_357 = 1320,
		weapon_ar2 = 1230,
		weapon_shotgun = 980,
		weapon_rpg = 2400, 		--Designer value
		weapon_frag = 400, 		--Designer value
		weapon_crossbow = 870	--Cost calc + (1/3) reduction
	}


	jcms.weapon_HL1Prices = {
		--Halflife source yay!!!!
	}

	jcms.weapon_ammoCosts = {
		_DEFAULT = 5.4,

		-- Default
		["ar2"] = 3,
		["ar2altfire"] = 64,
		["pistol"] = 1,
		["smg1"] = 2,
		["357"] = 6,
		["xbowbolt"] = 8,
		["buckshot"] = 6,
		["rpg_round"] = 70,
		["smg1_grenade"] = 65,
		["grenade"] = 47,
		["slam"] = 55,
		["alyxgun"] = 1.6,
		["sniperround"] = 15,
		["sniperpenetratedround"] = 18,
		["thumper"] = 15,
		["gravity"] = 12,
		["battery"] = 8,
		["gaussenergy"] = 13,
		["combinecannon"] = 26,
		["airboatgun"] = 18,
		["striderminigun"] = 7.3,
		["helicoptergun"] = 6.6,
		["9mmround"] = 1.2,
		["357round"] = 7.2,
		["buckshothl1"] = 4.2,
		["xbowbolthl1"] = 20,
		["mp5_grenade"] = 55,
		["rpg_rocket"] = 69,
		["uranium"] = 14,
		["grenadehl1"] = 48,
		["hornet"] = 3.5,
		["snark"] = 10,
		["tripmine"] = 54,
		["satchel"] = 50,
		["12mmround"] = 8.5,
		["striderminigundirect"] = 7.1,
		["combineheavycannon"] = 24,

		-- M9K
		["40mmgrenade"] = 65,
		["improvised_explosive"] = 47,
		["harpoon"] = 27,
		["nitrog"] = 40,
		["nervegas"] = 145, -- That stuff's ridiculously powerful
		["stickygrenade"] = 41,
		["satcannon"] = 185,
		["c4explosive"] = 33,
		["nuclear_warhead"] = 975,
		["proxmine"] = 45.65,

		["m202_rocket"] = 80,
		["matador_rocket"] = 80,
		["rpg_rocket"] = 80,

		-- Hunt Down The Freeman Weapon Pack
		["hdtf_ammo_9mm"] = 1.2,
		["hdtf_ammo_buckshot"] = 6.3,
		["hdtf_ammo_7.62mm"] = 3.6,
		["hdtf_ammo_7.92mm"] = 15.5,
		["hdtf_ammo_5.56mm"] = 2.6,
		["hdtf_ammo_pulse"] = 2.9,
		["hdtf_ammo_claymore"] = 56,
		["hdtf_ammo_molotov"] = 38,
		["hdtf_ammo_.44cal"] = 13.5,
		["hdtf_ammo_flare"] = 3.45,
		["hdtf_ammo_m67"] = 32,
		["hdtf_ammo_pills"] = 285,
		["hdtf_ammo_grenade"] = 48,
		["hdtf_ammo_.45cal"] = 1.65,

		-- HL2 Beta Weapon Pack
		-- (no idea why most of these were necessary, but I guess that's how it was in beta?)
		["bp_small"] = 1.75,
		["bp_medium"] = 2.75,
		["bp_large"] = 3.58,
		["bp_flare"] = 3.25,
		["bp_rocket"] = 70,
		["bp_hopwire"] = 50,
		["bp_molotov"] = 38,
		["bp_guard"] = 85,
		["bp_sniper"] = 19.25,
		["bp_flame"] = 3.3,
		["bp_immolator"] = 0.95,
		["bp_brickbat"] = 1.5,

		-- Serious Sam 1 & 2 Weapon Packs
		["cannonball"] = 79,
		["klodovik"] = 78,
		["napalm"] = 2.31,
		["seriousbomb"] = 1000,

		-- Chuck's Weaponry 2.0
		-- (I fucking hate this)
		["5.56x45mm"] = 3.8,
		["7.62x54mmr"] = 18.1,
		["7.62x39mm"] = 4.5,
		["7.62x51mm"] = 3.6,
		["5.45x39mm"] = 3.7,
		[".338 lapua"] = 20.8,
		[".44 magnum"] = 12.5,
		["9x19mm"] = 2.3,
		[".50 ae"] = 14,
		["smoke grenades"] = 25,
		["frag grenades"] = 49, -- why???
		["flash grenades"] = 30
	}

	jcms.weapon_ammoExplosive = {
		--Vanilla
		["smg1_grenade"] = true,
		["rpg_round"] = true,
		["grenade"] = true,
		["slam"] = true,

		--M9K
		["40mmgrenade"] = true,
		["improvised_explosive"] = true,
		["nitrog"] = true,
		["nervegas"] = true,
		["stickygrenade"] = true,
		["satcannon"] = true,
		["c4explosive"] = true,
		["nuclear_warhead"] = true,
		["proxmine"] = true,
		
		["m202_rocket"] = true,
		["matador_rocket"] = true,
		["rpg_rocket"] = true,

		--HDTF
		["hdtf_ammo_claymore"] = true,
		["hdtf_ammo_molotov"] = true,
		["hdtf_ammo_grenade"] = true,

		-- Serious Sam 1 & 2 Weapon Packs
		["cannonball"] = true,
		["klodovik"] = true,
		["napalm"] = true,
		["seriousbomb"] = true,

		-- Chuck's Weaponry 2.0
		["frag grenades"] = true,
	}

	jcms.weapon_statsCache = jcms.weapon_statsCache or {}

	function jcms.gunstats_GetExpensive(class)
		local gunData = weapons.Get(class) or jcms.default_weapons_datas[class]
		if not gunData then return end
		if not gunData.Primary then
			ErrorNoHalt("Weapon set up incorrectly: '" .. class .. "' from the base '" .. tostring(gunData.Base) .. "' go bother the weapon's dev to fix it")
			return
		end

		local stats = {}
			stats.name = tostring(gunData.PrintName or class)
			stats.baseclass = tostring(gunData.Base) or "weapon_base"
			stats.category = tostring(gunData.Category or "_")

			if type(gunData.SubCategory) == "string" then
				stats.category = stats.category .. " - " .. gunData.SubCategory
			end

			stats.costOverride = gunData.JCMS_COSTOVERRIDE
			local radAccuracy = true

			if (gunData.SciFiWorldStats) then
				if class == "sfw_custom" then return end
				-- Darken217's SciFi Weapons
				stats.base = "Darken217's SciFi Weapons"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.SciFiWorldStats.ClipSize or gunData.Primary.ClipSize or 0
				if gunData.SciFiWorldStats.Primary.DamageComposition then
					local comp = gunData.SciFiWorldStats.Primary.DamageComposition
					local _,pellets = tostring(comp):match("%d+ +%* +(%d+)")
					stats.numshots = tonumber(pellets) or 1
				else
					stats.numshots = 1
				end

				stats.damage = gunData.SciFiWorldStats.Primary.DamageAmount or 0
				if not gunData.SciFiWorldStats.Primary.FireRate then
					stats.firerate = 0.25
				else
					stats.firerate = tonumber(gunData.SciFiWorldStats.Primary.FireRate[1].RateDelay) or 0.25
				end
				stats.automatic = gunData.Primary.Automatic
				stats.accuracy = gunData.SciFiACC or 0
				radAccuracy = false
			elseif gunData.Primary.RPM and (gunData.Primary.Recoil or gunData.RecoilAmount) and (gunData.Primary.Spread or gunData.Primary.SpreadHip) then
				-- M9K or TFA
				stats.base = gunData.IsTFAWeapon and "TFA" or "M9K"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0
				stats.numshots = gunData.Primary.NumShots or 1

				stats.damage = gunData.Primary.Damage or 0

				if gunData.IsTFAWeapon then
					--stats.damage = stats.damage / math.sqrt(stats.numshots)
					-- TODO investigate whatever the hell TFA is doing with numshots, it's definitely distributing damage but non-linearly
				end

				stats.firerate = 60 / (tonumber(gunData.Primary.RPM) or 1)
				stats.automatic = gunData.Primary.Automatic
				stats.accuracy = gunData.Primary.Spread or gunData.Primary.SpreadHip or 0
				radAccuracy = true
			elseif gunData.ArcCW then
				-- ArcCW
				stats.base = "ArcCW"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0
				stats.numshots = gunData.Num or 1

				stats.damage = math.Round( (gunData.Damage or 0) / stats.numshots, 1 )
				stats.firerate = gunData.Delay or 0
				stats.automatic = gunData.Primary.Automatic
				stats.accuracy = (gunData.AccuracyMOA or 0)/60
				radAccuracy = false
			elseif gunData.CW20Weapon then
				-- Chuck's Weaponry 2.0
				stats.base = "CW2.0"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0
				stats.numshots = gunData.Shots or 1

				stats.damage = gunData.Damage or 0
				stats.firerate = gunData.FireDelay or 0
				stats.automatic = gunData.Primary.Automatic
				stats.accuracy = (gunData.AimSpread or 0) + (gunData.SpreadPerShot or 0)
				radAccuracy = true
			elseif stats.baseclass:sub(1, 5) == "fas2_" then
				-- FA:S 2.0 Alpha SWEPs
				stats.base = "FA:S 2.0 Alpha SWEPs"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0
				stats.numshots = gunData.Shots or 1

				stats.damage = gunData.Damage or 0
				stats.firerate = gunData.FireDelay or 0
				stats.automatic = gunData.Primary.Automatic
				stats.accuracy = gunData.HipCone or 0
				radAccuracy = true
			elseif gunData.ARC9 then
				-- Arc9
				stats.base = "ARC9"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Ammo) or "") or tonumber(gunData.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.ClipSize
				stats.numshots = gunData.Num or 1

				stats.damage = gunData.DistributeDamage and math.Round( gunData.DamageMax / stats.numshots, 1 ) or gunData.DamageMax
				stats.firerate = 60/gunData.RPM

				stats.accuracy = (tonumber(gunData.Spread) or 0) + (tonumber(gunData.SpreadAddHipFire) or 0)
			elseif gunData.ArcticTacRP then
				stats.base = "Tactical RP"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Ammo) or "") or tonumber(gunData.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.ClipSize
				stats.numshots = gunData.Num or 1

				stats.damage = gunData.Damage_Max
				stats.firerate = 60/gunData.RPM

				stats.accuracy = (tonumber(gunData.Spread) or 0)
			elseif gunData.Base == "mg_base" then --MW Base --TODO: See if there's a better way to detect this base.
				stats.base = "MW Base"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0

				stats.numshots = gunData.Bullet.NumBullets or 1

				stats.damage = gunData.Bullet.Damage[1] / stats.numshots
				stats.firerate = 60/gunData.Primary.RPM

				stats.accuracy = (gunData.Cone.Hip) or 0 --Not 100% sure I've done this correctly - j
				radAccuracy = false
			elseif string.StartsWith(gunData.Base or "", "draconic_") then --Draconic Base -- TODO: See if there's a better way to detect this base
				stats.base = "Draconic"

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0
				stats.numshots = gunData.Primary.NumShots or 1

				stats.damage = gunData.Primary.Damage
				stats.firerate = 60/(gunData.Primary.RPM or 60)

				stats.accuracy = (gunData.Primary.Spread or 1) / (gunData.Primary.SpreadDiv or 1)

				stats.automatic = gunData.Primary.Automatic
			else
				-- Fallback
				stats.base = "Default"

				if gunData.IsM10KSWEP then -- Already accounted for on her end, so I'm just setting the name here
					stats.base = "16's M10K"
				end

				local ammotype = game.GetAmmoName( game.GetAmmoID(tostring(gunData.Primary.Ammo) or "") or tonumber(gunData.Primary.Ammo)  ) or "none"
				stats.ammotype_lkey = ammotype .. "_ammo"
				stats.ammotype = ammotype:lower()

				stats.clipsize = gunData.Primary.ClipSize or 0
				stats.numshots = gunData.Primary.NumShots or gunData.Primary.NumBullets or gunData.Primary.NumberofShots or 1

				stats.damage = gunData.Primary.Damage
				if not stats.damage then
					if gunData.Primary.MinDamage and gunData.Primary.MaxDamage then
						stats.damage = (gunData.Primary.MinDamage + gunData.Primary.MaxDamage)/2
					else
						local ammoId = game.GetAmmoID(stats.ammotype)
						if ammoId >= 0 then
							stats.damage = game.GetAmmoPlayerDamage(ammoId)
						else
							stats.damage = 2
						end
					end
				end

				stats.automatic = gunData.Primary.Automatic
				if gunData.Primary.CurrentSpread then
					stats.accuracy = gunData.Primary.CurrentSpread
					radAccuracy = false
				else
					stats.accuracy = gunData.Primary.Cone or gunData.Primary.Spread or (gunData.Primary.Recoil or 0)/85
					if gunData.Primary.MaxSpread and gunData.Primary.MinSpread then
						stats.accuracy = (gunData.Primary.MinSpread + gunData.Primary.MaxSpread)/2
					end
					radAccuracy = true
				end

				if type(gunData.Tick) == "number" and gunData.Primary.Delay then
					-- DOOM 2 guns use this. Thanks traeesen for helping me figure it out
					stats.firerate = gunData.Primary.Delay * gunData.Tick
				else
					stats.firerate = gunData.Primary.Delay or gunData.Delay or gunData.FireDelay or 1
					if gunData.Primary.RPM then
						stats.firerate = 60 / gunData.Primary.RPM
					end
				end
			end

			if stats.ammotype == "" or
				stats.ammotype == "none" or
				stats.ammotype == false or
				stats.ammotype == "false" then
				stats.ammotype = "none"
			end

			if stats.clipsize < 0 then
				stats.clipsize = tonumber(gunData.Primary.DefaultClip) or 0
			end
			stats.clipsize = math.min(stats.clipsize, 9999) --Infinite clip sizes cause issues.

			if SERVER and gunData.ViewModel and gunData.ViewModel ~= "" then
				--Note: This function gets called in render hooks, so we either need to cache this or only have the data serverside.
				local dur = jcms.gunstats_GetReloadTime( gunData.ViewModel )
				stats.reloadtime = dur
			else
				stats.reloadtime = 0
			end

			stats.accuracy = stats.accuracy or 0
			stats.accuracy = (isvector(stats.accuracy) and 0) or stats.accuracy
			if radAccuracy then
				stats.accuracy = math.Round(math.deg(stats.accuracy), 2)
			end

			stats.firerate_rps = 1 / stats.firerate
			stats.range = (20 + stats.numshots*1.2) / math.tan( math.rad(stats.accuracy) )

			if stats.firerate == 0 then
				stats.dps = stats.damage * stats.numshots
			else
				if stats.clipsize > 0 then
					stats.dps = stats.damage * stats.numshots / math.max(stats.firerate, 1/stats.clipsize)
				else
					stats.dps = stats.damage * stats.numshots / stats.firerate
				end
			end

			stats.slot = gunData.Slot or 5
			stats.icon = gunData.IconOverride

		if not jcms.weapon_statsCache[class] then
			jcms.weapon_statsCache[class] = stats
		end
		
		return stats
	end

	function jcms.gunstats_Get(class)
		local cached = jcms.weapon_statsCache[ class ]

		if cached == nil then
			s, rtn = pcall(jcms.gunstats_GetExpensive, class)

			if s and type(rtn) == "table" then
				cached = rtn
			else
				cached = false
			end

			jcms.weapon_statsCache[ class ] = cached
		end
		
		if cached then 
			return cached -- so that we return 'nil' instead of 'false'
		end
	end

	if CLIENT then
		function jcms.gunstats_GetMat(class)
			if not jcms.gunMats[ class ] then
				local wepstats = jcms.gunstats_Get(class)

				jcms.gunMats[class] = Material(wepstats and wepstats.icon or "vgui/entities/"..class..".png")
				if jcms.gunMats[class]:IsError() then
					jcms.gunMats[class]  = Material("entities/"..class..".png")
				end
			end

			return jcms.gunMats[ class ]
		end
	end

	function jcms.gunstats_GetReloadTime( viewModelName )
		local viewModelEnt = ents.Create("prop_physics")
		viewModelEnt:SetModel(viewModelName)

		local seqId = viewModelEnt:SelectWeightedSequenceSeeded( ACT_VM_RELOAD, 0 ) --If anyone's given their weapons randomised reload speeds they're bastards. - J
		if seqId < 0 then
			for i, sqname in ipairs(viewModelEnt:GetSequenceList()) do
				if sqname:lower():find("reload") == 1 then
					seqId = i
					break
				end
			end
		end

		local dur = viewModelEnt:SequenceDuration(seqId)
		viewModelEnt:Remove()
		return dur
	end

	function jcms.gunstats_CountGivenAmmoFromLoadoutCount(stats, count) -- How much ammo is given for a weapon bought X times.
		if stats.clipsize == 1 then
			return (count + 2) * stats.clipsize
		else
			return (count + 1) * stats.clipsize
		end
	end

	function jcms.gunstats_ExtraAmmoCostData(stats, extra_count) -- Add this cost to base cost
		return math.ceil( math.max(1, stats.clipsize) * (jcms.weapon_ammoCosts[stats.ammotype] or jcms.weapon_ammoCosts._DEFAULT) * (extra_count or 0) )
	end

	function jcms.gunstats_CountMaximumAffordableCount(stats, cash)
		return math.floor( cash / ( (jcms.weapon_ammoCosts[stats.ammotype] or jcms.weapon_ammoCosts._DEFAULT) * math.max(1, stats.clipsize) ) )
	end

	function jcms.gunstats_CalcWeaponPrice(stats, noDivider)
		if type(stats) ~= "table" then return 0 end

		if stats.costOverride then 
			return stats.costOverride
		end

		-- // Calculate our average time between shots, accounting for reload. {{{
			local fullCycle = (stats.firerate * math.max(stats.clipsize, 1)) + stats.reloadtime
			local avgFireRate = fullCycle / math.max(stats.clipsize, 1)
			avgFireRate = 1 / avgFireRate

			if math.max(stats.clipsize, 1) == 1 then --If we only have 1 shot, only one of these values matters.
				avgFireRate = math.min(1/stats.reloadtime, stats.firerate_rps)
			end
		-- // }}}

		--Fallback to 100 if we have no damage stat. Avoids anything *too* broken becoming cheap.
		local dmgShot = (stats.damage == 0 and 100) or stats.damage
		local damagePer = dmgShot * math.max(stats.numshots, 1) --damage per shot / ammo spent
		local ammoCost = jcms.weapon_ammoCosts[stats.ammotype] or jcms.weapon_ammoCosts._DEFAULT

		damagePer = math.max(damagePer, ammoCost) --Not ideal. Used to keep things with projectile weapons in-check. Vaguely.

		local ammoEfficiency = math.max(damagePer / ammoCost, 1)
		local starterClipCost = math.max(stats.clipsize, 1) * ammoCost

		local accuracyFac = math.log(math.max(stats.accuracy, 1) + 2, 2) -- <1 deg inaccuracy ignored (has an exaggerated effect)

		-- // Damage per Second and Kills per Second {{{
			local dpsCost = (avgFireRate * damagePer) / accuracyFac
			local kps = math.min(avgFireRate, dpsCost/50) --Kills per second (approximation)

			if jcms.weapon_ammoExplosive[stats.ammotype] then --If we (probably) have splash damage, KPS should be high.
				dpsCost = dpsCost * accuracyFac --If we're AOE we probably don't care much about accuracy
				kps = dpsCost  --(Yes I know this is ridiculously large).
			end
			kps = math.min(kps, 200) --Beyond a certain point it doesn't really matter any more.
		-- // }}}

		--Stat weighting.
		local scaledDPSCost = ( kps + (dpsCost / 50) ) * 50/2
		local scaledEfficiencyCost = ammoEfficiency^(2/3)

		--Final cost.
		local cost = (scaledDPSCost * scaledEfficiencyCost + starterClipCost) * 2.75

		local divider = 5		-- Never noticed this, but I like it -J.
		if cost >= 2000 then
			divider = 100
		elseif cost >= 400 then
			divider = 50
		elseif cost  >= 150 then
			divider = 20
		elseif cost >= 20 then
			divider = 10
		end

		if noDivider then
			return math.ceil(cost)
		else
			return math.ceil(cost/divider)*divider - 1
		end
	end

-- }}}


if CLIENT then
	jcms.weapon_prices = jcms.weapon_prices or {}
	jcms.weapon_loadout = jcms.weapon_loadout or {}
	jcms.weapon_favourites = jcms.weapon_favourites or {}

	concommand.Add("jcms_switchtostunstick", function(ply, cmd, args)
		local stunstickClass = "weapon_stunstick"

		local classData = jcms.class_GetData(ply)
		if classData and type(classData.stunstickOverride) == "string" then
			stunstickClass = classData.stunstickOverride
		end

		for i, wep in ipairs( ply:GetWeapons() ) do
			if IsValid(wep) and (wep:GetClass() == stunstickClass) then
				input.SelectWeapon(wep)
				break
			end
		end
	end)
end

if SERVER then 
	jcms.weapon_predefinedPrices = {
		-- Toybox Classics
		weapon_burnmaster6000 = 8499,
		weapon_electrocannon = 9999,
		weapon_song22horn = 29299,
		weapon_freezeray = 13999,
		weapon_autofists = 14999,
		weapon_rapidrail = 17599,
		weapon_gunstrumental = 15799,

		-- Hunt Down The Freeman
		hdtf_hl2_pistol = 349,
		hdtf_pistol = 349,
		hdtf_1911 = 299,
		hdtf_wrench = 199,
		hdtf_m16 = 899,
		hdtf_minigun = 19699, -- infinite ammo??
		hdtf_skorpion = 549,
		hdtf_doublebarrel = 799,
		hdtf_ar2 = 699,
		hdtf_knife = 189,
		hdtf_machete = 199, -- ah yes functionally identical melee weapons
		hdtf_shotgun = 679,
		hdtf_mp5 = 539,
		hdtf_tmp = 539,
		hdtf_oneshotgun = 699,
		hdtf_axe = 219,
		hdtf_ak47 = 729,
		hdtf_awp = 999,
		hdtf_sigxi = 869,
		hdtf_magnum = 469,
		hdtf_m67 = 219,
		hdtf_molotov = 199,
		hdtf_rem700 = 989,
		hdtf_kar98 = 1099,
		hdtf_grenade = 259,
		hdtf_claymore = 649,

		-- HL2 Beta Weapons Pack
		weapon_bp_irifle = 629,
		weapon_bp_flaregun = 139,
		weapon_bp_alyxgun = 379,
		weapon_bp_radio = 7999,
		weapon_bp_taucannon  = 5499,
		weapon_bp_ar1 = 699,
		weapon_bp_smg3 = 529,
		weapon_bp_oicw = 819,
		weapon_bp_rtboicw = 819,
		weapon_bp_smg2 = 529,
		weapon_bp_stickylauncher = 3399,
		weapon_bp_annabelle = 759,
		weapon_bp_shotgun = 659,
		weapon_bp_hmg1 = 999,
		weapon_bp_sniper = 1299,
		weapon_bp_immolator = 1199,
		weapon_bp_cocktail = 229,
		weapon_bp_hopwire = 399,
		weapon_cp_hopwire = 399,
		weapon_bp_launcher = 1399,
		weapon_bp_rlauncher = 1199,
		weapon_bp_guardgun = 3899,
		weapon_bp_flamethrower = 1499,

		-- L4D2 weapon pack
		weapon_l4d2_chainsaw = 3599,

		-- Serious Sam
		weapon_ss2_seriousbomb = 12499,
		weapon_ss2_zapgun = 2999,
		weapon_ss2_colt = 3299,
		weapon_ss2_colt_dual = 3699,

		-- M9K
		m9k_davy_crockett = 17000,
		m9k_orbital_strike = 8000,
		m9k_nitro = 1600,
		m9k_m61_frag = 800,
		m9k_ied_detonator = 1000,
		m9k_m79gl = 2800,
		m9k_sticky_grenade = 1100,
		m9k_suicide_bomb = 2000,
		
		-- DOOM 3
		weapon_doom3_chainsaw = 1199,
		weapon_doom3_grenade = 799,
		weapon_doom3_bfg = 3199,
		-- Darken217's SciFi Armory
		sfw_eblade = 329,
		sfw_hornet = 699,
		sfw_stinger = 1899,
		sfw_dartgun = 559,
		sfw_pulsar = 6299, -- Deals damage to helicopters, infinite ammo, decent alt firing mode.
		sfw_lapis = 199,
		sfw_vapor = 3999, -- Extremely strong, deals damage to helis, nuke altfire that can also instakill gunships and medium-sized hordes.
		sfw_fallingstar = 1999,
		sfw_storm = 629, -- Requires no reloads, otherwise decent shotgun.
		sfw_phasma = 349,
		sfw_zeala = 5999, -- Black hole gun. Has infinite ammo.
		sfw_astra = 3999, -- Infinite ammo but otherwise a very niche pick.
		sfw_prisma = 3599, -- Infinite ammo. Quite miserable against hordes.
		sfw_supra = 5599, -- Infinite ammo grenade launcher.
		sfw_vectra = 3599, -- Infinite ammo. Miserable against, well, most things.
		sfw_alchemy = 4999, -- Infinite ammo. Useful elements.
		sfw_helios = 1299, -- Chain-explosive revolver.
		sfw_phoenix = 699,
		sfw_ember = 449,
		sfw_seraphim = 849,
		sfw_pyre = 1699,
		sfw_hwave = 699,
		sfw_saphyre = 2399, -- Heals user
		sfw_pandemic = 799,
		sfw_draco = 759,
		sfw_aquamarine = 829,
		sfw_umbra = 4999, -- Short-range weapon that heals user and has nigh-infinite ammo
		sfw_neutrino = 1799,
		sfw_hellfire = 699, -- Good altfire.
		sfw_grinder = 1099, -- Powerful against hordes.
		sfw_corruptor = 1999, -- Self-sustaining.
		sfw_behemoth = 1299,
		sfw_trace = 899,
		sfw_blizzard = 699,
		sfw_cryon = 699,
		sfw_jotunn = 299, -- probably the worst pick for this gamemode.
		sfw_thunderbolt = 499,
		sfw_acidrain = 999,
		sfw_fathom = 319,
		sfw_meteor = 1799,
		sfw_vk21 = 519,

		-- Sanctum 2
		sanctum2_bc = 1199,
		sanctum2_sg = 669,
		sanctum2_tr = 899,

		-- DOOM 2 Weapons
		doom_weapon_plasmagun = 899,

		-- Laser Guns
		weapon_lasermgun = 9599,
		weapon_laserrpg = 9999,
		weapon_laserrifle1 = 49999,

		-- Robotboy655's Weapons
		weapon_lightsaber = 7999,
		weapon_nyangun = 6999,

		-- DOOM 2016/Eternal Weapons
		weapon_dredux_d2016_bfg = 4599,
		weapon_dredux_d2016_chaingun = 569,
		weapon_dredux_d2016_double_barrel = 699,
		weapon_dredux_d2016_gauss = 789,
		weapon_dredux_d2016_heavy_ar = 499,
		weapon_dredux_d2016_pistol = 249,
		weapon_dredux_d2016_plasma = 459,
		weapon_dredux_d2016_rocketlauncher = 2799,
		weapon_dredux_d2016_shotgun = 489,
		weapon_dredux_d2016mp_boltrifle = 599,
		weapon_dredux_d2016mp_pistol = 259,
		weapon_dredux_de_bfg = 4599,
		weapon_dredux_de_chaingun = 579,
		weapon_dredux_de_crucible = 2999,
		weapon_dredux_de_gauss = 789,
		weapon_dredux_de_hammer = 1499,
		weapon_dredux_de_heavy_ar = 519,
		weapon_dredux_de_pistol = 249,
		weapon_dredux_de_plasma = 459,
		weapon_dredux_de_rocketlauncher = 2799,
		weapon_dredux_de_shotgun = 489,
		weapon_dredux_de_supershotgun = 699,
		weapon_dredux_de_unmaker = 1999,

		-- Other
		ultra_rail_gun = 1999,
		weapon_undertale_sans = 3799,
		nature_staff = 3099,
		weapon_catgun = 489,
		["super nuke"] = 16999
	}

	jcms.weapon_prices = jcms.weapon_prices or table.Copy(jcms.weapon_HL2Prices)
	
	jcms.weapon_blacklist = {
		["none"] = true,
		["weapon_medkit"] = true, 
		["weapon_flechettegun"] = true, 
		["weapon_fists"] = true,
		["weapon_physcannon"] = true,
		["sfw_custom"] = true,
		["weapon_undertale_sans_admin"] = true,
		["weapon_l4d2_first_aid_kit"] = true,
		["weapon_vj_controller"] = true
	}

	jcms.weapon_allowedAmmoTypes = {
		-- These ammo types will never count as useless and will always be added to the player.
		["doom_freezegrenade"] = true,
		["doom_grenade"] = true,
		["doom_flamebelch"] = true,
		["doom_bloodpunch"] = true
	}
	
	if not jcms.specialmap_dontUseWeaponPrices then
		local weaponPricesFile = "mapsweepers/server/weapon_prices.json"
		hook.Add("InitPostEntity", "jcms_WeaponPrices", function(ply)

			table.Empty(jcms.weapon_prices)
			if file.Exists(weaponPricesFile, "DATA") then
				local json = file.Read(weaponPricesFile, "DATA")

				if json then
					local success, rtn = pcall(util.JSONToTable, json)
					if success and type(rtn) == "table" then
						for class, price in pairs(rtn) do
							if type(class) == "string" and type(price) == "number" and (weapons.GetStored(class) or jcms.default_weapons_datas[class]) then
								jcms.weapon_prices[ class ] = math.ceil( math.Clamp(price, 0, 16777215) )
							end
						end
						
						jcms.printf("Loaded weapon prices from '%s'.", weaponPricesFile)
					else
						jcms.printf("FAILED to load weapon prices from '%s'. Corrupted data.", weaponPricesFile)
					end
				end
			end

			for class, price in pairs(jcms.weapon_predefinedPrices) do
				if not weapons.GetStored(class) then continue end -- Doesn't exist
				jcms.weapon_prices[class] = jcms.weapon_prices[class] or price
			end

			for class, price in pairs(jcms.weapon_HL2Prices) do 
				jcms.weapon_prices[class] = jcms.weapon_prices[class] or price
			end
			
			for i, data in ipairs( weapons.GetList() ) do
				if data.Spawnable then
					local class = data.ClassName
					if jcms.weapon_blacklist[ class ] then continue end
					if jcms.weapon_prices[ class ] then continue end
					
					local success, rtn = pcall(jcms.gunstats_GetExpensive, class)
					if success and type(rtn) == "table" then
						jcms.weapon_prices[ class ] = jcms.gunstats_CalcWeaponPrice(rtn)
					else
						jcms.printf("Weapon: '%s' caused an error/contains garbage data.", class)
						jcms.weapon_prices[ class ] = 0
					end
				end
			end
		end)

		hook.Add("ShutDown", "jcms_SaveWeaponPrices", function()
			local success, rtn = pcall(util.TableToJSON, jcms.weapon_prices, true)
			if success and rtn then
				success = file.Write(weaponPricesFile, rtn)

				if success then
					jcms.printf("Saving weapon prices to '%s'.", weaponPricesFile)
				else
					jcms.printf("Failed to save weapon prices. Error: %s", tostring(rtn))
				end
			else
				jcms.printf("Failed to save weapon prices, bad data inside jcms.weapon_prices table!")
			end
		end)
	end

end
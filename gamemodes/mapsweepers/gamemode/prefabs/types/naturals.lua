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

local prefabs = jcms.prefabs

-- // Ambient prefabs {{{
	prefabs.wall_charger = {
		natural = true,
		weight = 0.45,

		check = function(area)
			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 48, 32)
			
			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("item_healthcharger")
			if not IsValid(ent) then return end

			ent:SetPos(data.pos)
			ent:SetAngles(data.normal:Angle())
			ent:Spawn()
			return ent
		end
	}
	
	prefabs.barricades = {
		natural = true,
		weight = 0.12,

		check = function(area)
			return jcms.mapgen_AreaFlat(area) and ( area:GetSizeX()*area:GetSizeY() ) > 60000
		end,

		areaWeight = function(area)
			return (jcms.mapdata.areaDepths[area] or 0)/3 + (#area:GetVisibleAreas() / jcms.mapdata.visUnrestricted.max)*2 + 1
		end,

		stamp = function(area, data)
			local squareVariant = math.random() < 0.37
			
			if squareVariant then
				local squish = math.Rand(0.25, 0.5)
				local inverseVariant = math.random() < 0.15
				for i=1,4 do
					if math.random() < 0.25 then continue end
					local v = LerpVector(squish, area:GetCorner(i-1), area:GetCenter())
					
					for j=1,2 do
						local prop = ents.Create("jcms_breakable")
						local ang = Angle(0, (j==1 and 90 or 0) + (inverseVariant and (i*90) or (i*90+180)), 0)
						prop:SetPos(v + ang:Right()*64)
						prop:SetAngles(ang)
						prop:SetModel("models/props_phx/construct/concrete_barrier0"..(math.random() < 0.33 and 0 or 1)..".mdl")
						prop:SetMaxHealth(300)
						prop:SetHealth(300)
						prop:Spawn()
					end
					
					if math.random() < 0.3 then
						-- Extra
						local extrapos = LerpVector(math.Rand(0.05, 0.15), v, area:GetCenter()) + Vector(math.random(-32, 32), math.random(-32, 32), 0)
						local extraangle = Angle(0, math.random(1, 4)*90 + math.random(-15, 15), 0)
						if math.random() < 0.35 then
							local prop = ents.Create("item_item_crate")
							prop:SetPos(extrapos)
							prop:SetAngles(extraangle)
							prop:SetKeyValue("ItemClass", "jcms_dynamicsupply")
							prop:SetKeyValue("ItemCount", math.random()<0.1 and 2 or 1)
							prop:Spawn()
						else
							local prop = ents.Create("prop_physics")
							prop:SetPos(extrapos)
							prop:SetAngles(extraangle)
							prop:SetModel(math.random()<0.7 and "models/props_c17/oildrum001.mdl" or "models/props_c17/oildrum001_explosive.mdl")
							prop:Spawn()
						end
					end
				end
			else
				local v = area:GetRandomPoint()
				local prop = ents.Create("jcms_breakable")
				prop:SetPos(v)
				prop:SetAngles(Angle(0, math.random(1, 4)*90, 0))
				prop:SetModel("models/props_phx/construct/concrete_barrier0"..(math.random() < 0.33 and 0 or 1)..".mdl")
				prop:SetMaxHealth(350)
				prop:SetHealth(350)
				prop:Spawn()
			end
		end
	}
	
	prefabs.oil = {
		natural = true,
		weight = 0.23,

		check = function(area)
			return area:IsFlat() and ( area:GetSizeX()*area:GetSizeY() ) > 60000
		end,

		stamp = function(area, data)
			local v = area:GetCenter() + area:GetRandomPoint()
			v:Mul(0.5)

			local smallModels = {
				"models/props_junk/propane_tank001a.mdl",
				"models/props_junk/gascan001a.mdl",
				"models/props_explosive/explosive_butane_can.mdl",
				"models/props_explosive/explosive_butane_can02.mdl"
			}

			local function getModel(smallChance, dudChance)
				if math.random() < (smallChance or 0.2) then
					return smallModels[ math.random(1, #smallModels) ]
				elseif math.random() < (dudChance or 0.2) then
					return "models/props_c17/oildrum001.mdl"
				else
					return "models/props_c17/oildrum001_explosive.mdl"
				end
			end
			
			local prop = ents.Create("prop_physics")
			prop:SetPos(v)
			prop:SetAngles(Angle(0, math.random()*360, 0))
			prop:SetModel(getModel(0.1, 0.3))
			prop:Spawn()
			
			if math.random() < 1.3 then
				local prop = ents.Create("prop_physics")
				local a = math.random()*math.pi*2
				local away = math.random(31, 42)
				local cos, sin = math.cos(a)*away, math.sin(a)*away
				prop:SetPos(v + Vector(cos, sin, 0))
				prop:SetAngles(Angle(0, math.random()*360, 0))
				prop:SetModel(getModel(0.1, 0.4))
				prop:Spawn()
				
				if math.random() < 1 then
					local prop = ents.Create("prop_physics")
					local a = a + math.Rand(0.4, 0.6)*math.pi
					local away = math.random(30, 36)
					local cos, sin = math.cos(a)*away, math.sin(a)*away
					prop:SetPos(v + Vector(cos, sin, 16))
					prop:SetAngles(Angle(math.random()*360, math.random()*360, 90))
					prop:SetModel(getModel(0.25, 0.5))
					prop:Spawn()
				end
			end
		end
	}

	prefabs.supplies = {
		natural = true,
		weight = 1.5,

		check = function(area)
			return #area:GetVisibleAreas() <= jcms.mapgen_GetVisData().avg
		end,

		stamp = function(area, data)
			local v = area:GetCenter() + area:GetRandomPoint()
			v:Mul(0.5)

			local a = Angle( math.Rand(-5, 5), math.random() * 360, math.Rand(-5, 5) )
			local prop = ents.Create("item_item_crate")
			prop:SetPos(v)
			prop:SetAngles(a)
			prop:SetKeyValue("ItemClass", "jcms_dynamicsupply")
			prop:SetKeyValue("ItemCount", math.random() < 0.25 and 4 or 3)
			prop:Spawn()
		end
	}

	prefabs.ammocrate = {
		natural = true,
		weight = 0.11,

		check = function(area)
			if not jcms.mapgen_ValidArea(area) or not jcms.mapgen_AreaFlat(area) then return false end

			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 48, 128)
			
			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_ammo_crate")
			if not IsValid(ent) then return end

			data.pos = data.pos + data.normal * 24
			data.pos.z = data.pos.z - 32
			ent:Spawn()
			ent:SetPos(data.pos)
			ent:SetAngles(data.normal:Angle())
			return ent
		end
	}

	prefabs.emplacement = {
		natural = true,
		weight = 0.12,

		check = function(area)
			if not jcms.mapgen_ValidArea(area) then return false end
			if ( area:GetSizeX()*area:GetSizeY() ) <= 40000 then return false end
			if not jcms.mapgen_AreaFlat(area) then return false end

			local function doCheck(pos, ang, dist, span)
				local shootPos = ang:Up()
				shootPos:Mul(50)
				shootPos:Add(pos)

				local traceRes = {}
				local traceInfo = {
					mins = Vector(-4, -4, -4),
					maxs = Vector(4, 4, 4),
					mask = MASK_SHOT_HULL,
					output = traceRes,
					start = shootPos
				}

				local rotateAng = Angle(ang)
				local rotateSpan = span or 120
				local rotateSteps = 5
				rotateAng:RotateAroundAxis(jcms.vectorUp, -rotateSpan/2+rotateSpan/rotateSteps/2)

				local checkLength = dist or 512
				local checkPenaltySum = 0
				local checkPenaltyLimit = 1
				for i=1, rotateSteps do
					traceInfo.endpos = traceInfo.start + rotateAng:Forward()*checkLength
					util.TraceHull(traceInfo)

					local bad = traceRes.StartSolid or (traceRes.Fraction < 1)
					local checkPenalty = (bad and 1 or 0) * ( math.sin( math.Remap(i, 1, rotateSteps, 0, math.pi) )*0.8 + 0.2 )
					checkPenaltySum = checkPenaltySum + checkPenalty

					if checkPenaltySum >= checkPenaltyLimit then
						return false
					end

					rotateAng:RotateAroundAxis(jcms.vectorUp, rotateSpan/rotateSteps)
				end

				return true
			end

			local ang_overlook, pos_overlook = jcms.prefab_CalcOverlooking(area, false)			
			if doCheck(pos_overlook, ang_overlook) then
				return true, { pos = pos_overlook, ang = ang_overlook }
			else
				-- Try fallbacks because the overlooking edge is obstructed
				local edgeOrder = { 0, 1, 2, 3 }
				table.Shuffle(edgeOrder)

				local center = area:GetCenter()
				for _, edge in ipairs(edgeOrder) do
					local edgePos = jcms.mapgen_GetAreaEdgePos(area, edge, math.Rand(0.25, 0.75))
					local angle = (edgePos - center):Angle()
					angle.y = math.Round(angle.y / 90) * 90

					if doCheck(edgePos, angle) then
						return true, { pos = edgePos, ang = angle }
					end
				end
			end

			return false
		end,
		
		areaWeight = function(area)
			local zheight = (area:GetCenter().z + 32768) / 32768
			return (math.max(#area:GetVisibleAreas(), 1) * math.sqrt(zheight)) / ((jcms.mapdata.areaDepths[area] or 0) + 1)^2
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_emplacement")
			if not IsValid(ent) then return end

			ent:SetAngles(data.ang)
			ent:SetPos(data.pos)
			ent:Spawn()

			return ent
		end
	}

	prefabs.npc_portal = {
		natural = true,
		weight = 0.3,
		
		onlyMainZone = true,

		check = function(area)
			return ( area:GetSizeX()*area:GetSizeY() ) > 400
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_npcportal")
			if not IsValid(ent) then return end

			local randomPortalChance = 0.1
			if jcms.cvar_npcportal_random_chance then
				randomPortalChance = math.Clamp( jcms.cvar_npcportal_random_chance:GetFloat(), 0, 1 )
			end
			
			if not jcms.director or math.random() < randomPortalChance or jcms.director.faction == "everyone" then
				local factionNames = jcms.factions_GetOrder()
				if not jcms.cvar_customfactions_hell:GetBool() and (jcms.director.missionType == "hell" or jcms.director.missionType == "eschaton")  then -- restrict spawners to only vanilla factions on hell/eschaton if the cvar for that is on.
					factionNames = table.GetKeys(jcms.vanillaFactions)
					table.sort(factionNames)
				end
				ent:SetSpawnerType(factionNames[ math.random(1, #factionNames) ])
			else
				ent:SetSpawnerType(jcms.director.faction)
			end

			local v = jcms.mapgen_AreaPointAwayFromEdges(area, 64)
			v.z = v.z + 24
			ent:SetPos(v)
			ent:Spawn()
			return ent
		end
	}

	prefabs.jalopy = {
		natural = true,
		weight = 0.01,

		check = function(area)
			return jcms.mapgen_AreaFlat(area) and ( area:GetSizeX()*area:GetSizeY() ) >= 250000
		end,

		areaWeight = function(area)
			return (jcms.mapdata.areaDepths[area] or 0)
		end,

		stamp = function(area, data)
			local jalopy = ents.Create("prop_vehicle_jeep")
			jalopy:SetModel("models/vehicle.mdl")
			jalopy:SetKeyValue("vehiclescript", "scripts/vehicles/jalopy.txt")

			local v = jcms.mapgen_AreaPointAwayFromEdges(area, 250)
			v.z = v.z + 24
			jalopy:SetPos(v)
			jalopy:SetAngles(Angle(0, math.random(1, 4)*90 + math.Rand(-12, 12), 0))

			jalopy:Spawn()
			jalopy:Activate()
		end
	}

	--TODO: Check is entirely duplicate with the combine variant, stamp has minor variations, definitely want to standardise especially if we're making a 3rd
	prefabs.jcorp_shieldWall = {
		--natural = true,
		weight = 0.05,

		check = function(area)
			local minsize = 200
			local maxsize = 2000
			local minsize_alt = 130

			if jcms.mapdata.areaDepths[ area ] > 2 then
				return false
			end

			local sizeX = area:GetSizeX()
			local sizeY = area:GetSizeY()

			if (sizeX < minsize or sizeX > maxsize) or (sizeY < minsize or sizeY > maxsize) then
				-- still salvageable if it's a tiny area in a doorway
				local biggestSize = math.max(sizeX, sizeY)
				local smallestSize = math.min(sizeX, sizeY)
				if (biggestSize < minsize_alt) or (biggestSize > maxsize) or (smallestSize < 32) or (smallestSize >= minsize) then
					return false
				end

				local totals = {}
				local dictSide = {}
				local dictPriority = {}
				local function addToDict(what, side, priority)
					if type(what) == "CNavArea" then
						if what == area then return end
						if (not dictPriority[what]) or (dictPriority[what] < priority) then
							dictSide[what] = side
							dictPriority[what] = priority
						end
					elseif type(what) == "table" then
						for i, v in ipairs(what) do
							addToDict(v, side, priority)
						end
					end
				end

				for side=1, 4 do
					totals[side] = 0
					
					for i, a in ipairs(area:GetAdjacentAreasAtSide(side - 1)) do
						addToDict(a, side, 2)

						for sideOther=1, 4 do
							if (side-1) == ( (sideOther+1)%4 ) then continue end -- Don't go into the opposite direction
							addToDict(a:GetAdjacentAreasAtSide(sideOther), side, 1)
						end
					end
				end

				for a, side in pairs(dictSide) do
					totals[side] = totals[side] + a:GetSizeX()*a:GetSizeY()
				end

				local minareas = 370*370
				if not ((totals[1] >= minareas and totals[2] < minareas and totals[3] >= minareas and totals[4] < minareas)
				or (totals[1] < minareas and totals[2] >= minareas and totals[3] < minareas and totals[4] >= minareas)) then
					return false
				end
			end

			if not jcms.mapgen_AreaFlat(area) then
				return false
			end

			local origins = {}
			local divx = math.max(1, math.ceil( math.floor(sizeX / minsize) / 2 ))
			local divy = math.max(1, math.ceil( math.floor(sizeY / minsize) / 2 ))

			local corners = {}
			for i=1, 4 do corners[i] = area:GetCorner(i-1) end
			local midpoints = {}
			for i=1, 4 do midpoints[i] = LerpVector(0.5, corners[i], corners[(i%4)+1]) end

			local pad = 0.25
			for i=1, divx do
				local frac = (divx == 1) and 0.5 or math.Remap(i, 1-pad, divx+pad, 0, 1)
				table.insert(origins, LerpVector(frac, midpoints[2], midpoints[4]))
			end

			if not (divx == 1 and divy == 1) then
				for i=1, divy do
					local frac = (divy == 1) and 0.5 or math.Remap(i, 1-pad, divy+pad, 0, 1)
					table.insert(origins, LerpVector(frac, midpoints[1], midpoints[3]))
				end
			end

			table.Shuffle(origins)

			local traceLen = math.max( sizeX, sizeY ) + 180
			local dirs = {
				Vector(traceLen/2, 0, 0),
				Vector(0, traceLen/2, 0),
			}

			local traceRes = {}
			local traceData = {
				output = traceRes,
				mask = MASK_SOLID_BRUSHONLY
			}

			local raiseVector = Vector(0, 0, 24)

			for i, origin in ipairs(origins) do
				origin:Add(raiseVector)
				traceData.start = origin

				for j, dir in ipairs(dirs) do 
					traceData.endpos = Vector(traceData.start)
					traceData.endpos:Add(dir)
					util.TraceLine(traceData)

					if traceRes.Hit then
						local v1 = Vector(traceRes.HitPos)
						v1:Sub(raiseVector)

						traceData.endpos:Sub(dir)
						traceData.endpos:Sub(dir)
						util.TraceLine(traceData)

						if traceRes.Hit then
							local v2 = Vector(traceRes.HitPos)
							v2:Sub(raiseVector)
							
							origin:Sub(raiseVector)
							dir:Normalize()

							return true, {
								origin = origin, 
								dir = dir,
								len = v1:Distance(v2),
								v1 = v1,
								v2 = v2
							}
						end
					end
				end
			end
		end,

		stamp = function(area, data)
			local raiseVector = Vector(0, 0, 32)
			local ang = data.dir:Angle()
			ang:RotateAroundAxis(jcms.vectorUp, -90)
			
			local prop1 = ents.Create("prop_dynamic")
			prop1:SetModel("models/props_combine/combine_fence01a.mdl")
			prop1:SetPos(data.v1 + raiseVector + ang:Forward()*1.6)
			prop1:SetAngles(ang)
			prop1:Spawn()
			prop1:PhysicsInitStatic(SOLID_NONE)
			prop1:SetColor(Color(255, 0, 0))	--TOOD: Custom texture would be better
			
			local prop2 = ents.Create("prop_dynamic")
			prop2:SetModel("models/props_combine/combine_fence01b.mdl")
			prop2:SetPos(data.v2 + raiseVector + ang:Forward()*1.6)
			prop2:SetAngles(ang)
			prop2:Spawn()
			prop2:PhysicsInitStatic(SOLID_NONE)
			prop2:SetColor(Color(255, 0, 0))

			local height = 172
			local field = ents.Create("jcms_forcefield")
			field:SetupForceField(data.v1, data.v2, height)
			field:Spawn()
			field:SetFieldType(jcms.FORCEFIELD_TYPE_JCORP)
			field:SetFieldColor(Vector(2,0,0)) --2 instead of 1 makes it a bit brighter / easier to see
			field:SetFieldEnabled(false)

			field.jcms_fencePostProps = {prop1, prop2}

			local termSide = math.random() < 0.5 -- TODO Maybe choose the most visible/safe of two
			local termPos1 = termSide and data.v1 or data.v2
			local termPos2 = Vector(termPos1)
			do
				local fwd = ang:Forward()
				local right = ang:Right()

				right:Mul( termSide and 1 or -1 )
				right:Mul(18)
				termPos1:Add(right)
				termPos2:Add(right)

				fwd:Mul(12)
				termPos1:Add(fwd)
				termPos2:Sub(fwd)
			end

			local term1 = ents.Create("jcms_terminal")
			term1:SetPos(termPos1)
			term1:SetAngles(ang)
			term1:Spawn()
			term1:InitAsTerminal("models/props_combine/combine_interface001a.mdl", "jcorp_shieldwall")
			term1:SetSkin(1)
			term1:SetNWString("jcms_terminal_theme", "jcorp")
			term1:SetColor(Color(128,0,0))		--TOOD: Custom texture would be better

			ang:RotateAroundAxis(jcms.vectorUp, 180)
			local term2 = ents.Create("jcms_terminal")
			term2:SetPos(termPos2)
			term2:SetAngles(ang)
			term2:Spawn()
			term2:InitAsTerminal("models/props_combine/combine_interface001a.mdl", "jcorp_shieldwall")
			term2:SetSkin(1)
			term2:SetNWString("jcms_terminal_theme", "jcorp")
			term2:SetColor(Color(128,0,0))

			term1.jcms_forceField = field
			term2.jcms_forceField = field
			term1.jcms_otherTerminal = term2
			term2.jcms_otherTerminal = term1
		end	
	}
-- // }}}

-- // Terminals {{{
	prefabs.cash_cache = {
		natural = true,
		weight = 0.27,

		check = function(area)
			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 48, 32)
			
			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_terminal")
			if not IsValid(ent) then return end

			ent:SetPos(data.pos)
			ent:SetAngles(data.normal:Angle())
			
			-- Ported over from previous 'jcms_cache' entity.
			local correctedAngle = ent:GetAngles()
			correctedAngle:RotateAroundAxis( correctedAngle:Up(), 180 )
			correctedAngle:RotateAroundAxis( correctedAngle:Right(), 90 )
			ent:SetAngles( correctedAngle )

			ent:Spawn()
			ent:SetColor(Color(255, 64, 64))
			ent:InitAsTerminal("models/props_combine/combine_emitter01.mdl", "cash_cache")
			return ent
		end
	}

	prefabs.gambling = {
		natural = true,
		weight = 0.012,

		check = function(area)
			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 48, 32)
			
			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_terminal")
			if not IsValid(ent) then return end

			ent:SetPos(data.pos + data.normal * 7)
			local correctedAngle = data.normal:Angle()
			correctedAngle:RotateAroundAxis( correctedAngle:Up(), -90 )
			correctedAngle:RotateAroundAxis( correctedAngle:Forward(), -4 )
			ent:SetAngles( correctedAngle )

			ent:Spawn()
			ent:SetColor(Color(121, 64, 255))
			ent:InitAsTerminal("models/props_c17/cashregister01a.mdl", "gambling")
			ent.jcms_hackType = nil
			return ent
		end
	}

	prefabs.upgrade_station = {
		natural = true,
		weight = 0.14,

		check = function(area)
			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 48, 32)

			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_terminal")
			if not IsValid(ent) then return end

			ent:SetPos(data.pos)
			ent:SetAngles(data.normal:Angle())

			ent:Spawn()
			ent:InitAsTerminal("models/props_combine/combine_intwallunit.mdl", "upgrade_station")
			ent.jcms_hackType = nil
			return ent
		end
	}

	prefabs.respawn_chamber = {
		natural = true,
		weight = 0.1,

		check = function(area)
			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 24, 32)

			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_terminal")
			if not IsValid(ent) then return end

			ent:SetPos(data.pos + data.normal * 32)
			ent:DropToFloor()
			ent:SetAngles(data.normal:Angle())

			ent:SetColor( Color(222, 104, 238) )

			ent.respawnBeaconUsedUp = false
			ent.initializedAsRespawnBeacon = false

			AccessorFunc(ent, "jcms_respawnBeaconBusy", "RespawnBusy", FORCE_BOOL)
			
			function ent:DoPreRespawnEffect(ply, duration)
				jcms.DischargeEffect(self:WorldSpaceCenter(), duration)
				self:SetSequence("close")
				self:EmitSound("doors/doormove2.wav")
			end

			function ent:DoPostRespawnEffect(ply)
				local ed = EffectData()
				ed:SetColor(jcms.util_GetColorIntegerPvP(ply))
				ed:SetFlags(0)
				ed:SetEntity(ply)
				util.Effect("jcms_spawneffect", ed)
				jcms.net_SendRespawnEffect(ply)
				self.respawnBeaconUsedUp = true
				self:SetNWString("jcms_terminal_modeData", "0")
			end

			function ent:GetRespawnPosAng(ply)
				local ang = self:GetAngles()
				return self:GetPos() + ang:Up() * 9.175108 + ang:Forward() * 10
			end

			ent:Spawn()
			ent:InitAsTerminal("models/props_lab/hev_case.mdl", "respawn_chamber")
			return ent
		end
	}

	prefabs.gunlocker = {
		natural = true,
		weight = 0.09,

		check = function(area)
			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 60, 32)
			
			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_terminal")
			if not IsValid(ent) then return end

			ent:Spawn()
			ent:InitAsTerminal("models/jcms/mafia_locker.mdl", "gunlocker")
			ent:SetPos(data.pos)
			ent:SetAngles(data.normal:Angle())

			return ent
		end
	}

	-- models/props_wasteland/gaspump001a.mdl
	prefabs.nerve_gas_station = {
		natural = true,
		weight = 0.06,

		check = function(area)
			if not jcms.mapgen_ValidArea(area) then return false end

			local wallspots, normals = jcms.prefab_GetWallSpotsFromArea(area, 48, 128)
			
			if #wallspots > 0 then
				local rng = math.random(#wallspots)
				return true, { pos = wallspots[rng], normal = normals[rng] }
			else
				return false
			end
		end,

		stamp = function(area, data)
			local ent = ents.Create("jcms_terminal")
			if not IsValid(ent) then return end

			data.pos = data.pos + data.normal * 24
			data.pos = data.pos + Vector(0, 0, -48)
			ent:SetPos(data.pos)
			ent:SetAngles(data.normal:Angle())
			ent:Spawn()
			ent.jcms_gasCratePriceMul = 3
			ent.jcms_gasPurchases = 0
			ent.jcms_gasPurchasesMax = 32 -- explodes after this many
			ent.jcms_gasTypes = {
				[1] = {
					price = 300,
					color = Vector(0.95, 0.1, 0.1),
					func = "damage",
					radius = 300,
					interval = 0.33,
					duration = 20,
					power = 12
				},

				[2] = {
					price = 750,
					color = Vector(0.35, 0.8, 0.12),
					func = "heal",
					radius = 300,
					interval = 0.25,
					duration = 16,
					power = 4,
					extra = "jcms/beam_heal.png"
				},

				[3] = {
					price = 650,
					color = Vector(1, 0.95, 0.22),
					func = "bubblemantle",
					radius = 275,
					interval = 1,
					duration = 6,
					power = 1,
					extra = "effects/select_ring"
				}
			}

			ent:InitAsTerminal("models/props_wasteland/gaspump001a.mdl", "nerve_gas_station")
			ent.jcms_hackType = nil -- wanted to make them give you a discount when hacked but maybe not

			return ent
		end
	}
-- // }}}

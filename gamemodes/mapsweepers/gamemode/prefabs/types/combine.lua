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


prefabs.combine_floorturrets = {
	faction = "combine",
	weight = 1,
	onlyMainZone = true,

	check = function(area)
		if not jcms.mapgen_ValidArea(area) then return false end
		if area:GetSizeX() < 30 or area:GetSizeY() < 30 then return false end

		if not jcms.mapgen_AreaFlat(area) then 
			return false 
		end

		return true
	end,

	areaWeight = function(area)
		local centre = area:GetCenter() 
		local indoorTrace = util.TraceLine({
			start = centre,
			endpos = centre + Vector(0,0,32768),
			mask = MASK_SOLID_BRUSHONLY
		})

		local weight = indoorTrace.HitSky and 0.01 or 1 --Prefer indoors / hidden
		weight = weight * (#area:GetAdjacentAreas() <= 2 and 1 or 0.25)
		return weight  --* math.max(#area:GetVisibleAreas(), 1) / #area:GetAdjacentAreas() --Prefer Corners with high visible area-count.
	end,

	stamp = function(area, data)
		local ang, pos = jcms.prefab_CalcOverlooking(area, true)

		local ent = ents.Create("npc_turret_floor")
		if not IsValid(ent) then return end

		ent:SetAngles(ang)
		ent:SetPos(pos + Vector(0,0,5) + ang:Forward() * 30)
		
		ent:Spawn()
		ent:Fire("Disable")

		ent:Fire( "AddOutput", "OnTipped !self:SelfDestruct:0:1" )

		local timerName = "jcms_"..tostring(ent).."beep"
		local function ping()
			if not IsValid(ent) then
				timer.Remove(timerName)
				return
			end
	
			ent:EmitSound("NPC_FloorTurret.Ping")
		end

		timer.Create(timerName, 2, 10, ping) --20s

		timer.Simple(20, function()
			timer.Create(timerName, 1, 4, ping) --24s
		end)

		timer.Simple(24, function()
			timer.Create(timerName, 0.25, 8, ping) --26s
		end)

		timer.Simple(26, function()
			if not IsValid(ent) then return end
			ent:EmitSound("NPC_FloorTurret.Deploy")
			ent:Fire("Enable")
		end)

		return ent
	end
}

prefabs.combine_shieldwall = {
	--faction = "combine",
	weight = 0.5,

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
		
		local prop2 = ents.Create("prop_dynamic")
		prop2:SetModel("models/props_combine/combine_fence01b.mdl")
		prop2:SetPos(data.v2 + raiseVector + ang:Forward()*1.6)
		prop2:SetAngles(ang)
		prop2:Spawn()
		prop2:PhysicsInitStatic(SOLID_NONE)

		local height = 172
		local field = ents.Create("jcms_forcefield")
		field:SetupForceField(data.v1, data.v2, height)
		field:Spawn()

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
		term1:InitAsTerminal("models/props_combine/combine_interface001a.mdl", "combine_shieldwall")
		term1:SetSkin(1)

		ang:RotateAroundAxis(jcms.vectorUp, 180)
		local term2 = ents.Create("jcms_terminal")
		term2:SetPos(termPos2)
		term2:SetAngles(ang)
		term2:Spawn()
		term2:InitAsTerminal("models/props_combine/combine_interface001a.mdl", "combine_shieldwall")
		term2:SetSkin(1)

		term1.jcms_forceField = field
		term2.jcms_forceField = field
		term1.jcms_otherTerminal = term2
		term2.jcms_otherTerminal = term1

		-- Initially made them the same, but I wanna avoid having two rare hack types on both sides. Probably would be jarring.
		-- Besides, maybe having different types could lead to some fun interactions. Feel free to uncomment though -M
		--term2.jcms_hackType = term1.jcms_hackType
	end	
}
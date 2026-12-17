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

--[[
	A single rain particle/streak/drop/etc.

	I recommend against using this serverside. Exact positioning isn't important, so networking
	10 jillion rain particles to clients is a bad idea.
--]]

EFFECT.mat_rain = Material("jcms/storm/raindrop")

local rainNormal = Vector(0, 0.15, 1)
rainNormal:Normalize()

local rainLongUp = rainNormal * 24000
local rainSpawnUp = rainNormal * 1024
local rainLongDown = rainNormal * -32000

function EFFECT:Init(data)
	local origin = data:GetOrigin()
	
	self.drops = {}
	local dropCount = data:GetScale()

	local traceRes = {}
	local traceData = {
		mask = bit.bor(MASK_SHOT, CONTENTS_WATER),
		output = traceRes
	}

	if math.random() < 0.25 then
		traceData.mask = bit.bor(traceData.mask, CONTENTS_GRATE)
	end

	local minX, minY, minZ = math.huge, math.huge, math.huge
	local maxX, maxY, maxZ = -math.huge, -math.huge, -math.huge
	for i=1, dropCount do
		local dropPos = VectorRand(-1024, 1024)
		dropPos:Add(origin)

		local fromPos = Vector(dropPos)
		fromPos:Add(rainLongUp)

		traceData.start = dropPos
		traceData.endpos = fromPos
		util.TraceLine(traceData)
		
		if not traceRes.HitSky then
			continue
		end

		fromPos:Add(rainLongDown)
		fromPos:Add(rainLongDown)

		traceData.start = traceRes.HitPos
		traceData.endpos = fromPos
		util.TraceLine(traceData)

		if traceRes.Hit then
			local skyPos = traceRes.HitPos + rainSpawnUp
			local length = traceRes.HitPos:Distance(skyPos)
			local dropSpeed = math.Rand(2500, 4000)
			local time = length / dropSpeed

			table.insert(self.drops, {
				len = length,
				from = skyPos,
				to = traceRes.HitPos,
				t = -math.random(),
				tOut = time,
				splash = 0,
				scale = math.Rand(0.54, 1.28)^2,
				speed = dropSpeed
			})

			local x1, y1, z1 = skyPos:Unpack()
			local x2, y2, z2 = traceRes.HitPos:Unpack()
			minX = math.min(x1, x2)
			minY = math.min(y1, y2)
			minZ = math.min(z1, z2)
			maxX = math.max(x1, x2)
			maxY = math.max(y1, y2)
			maxZ = math.max(z1, z2)
		end
	end

	self:SetRenderBoundsWS(Vector(minX-4, minY-4, minZ-4), Vector(maxX+4, maxY+4, maxZ+4))
end

function EFFECT:Think()
	local selfTbl = self:GetTable()
	if (not selfTbl.drops) or (#selfTbl.drops <= 0) then return false end

	local dt = FrameTime()
	if dt <= 0 then return end

	for i=#selfTbl.drops, 1, -1 do
		local drop = selfTbl.drops[i]
		drop.t = math.min(drop.tOut, drop.t + dt)

		if drop.t >= drop.tOut then
			drop.splash = drop.splash + dt*8
			if drop.splash > 1 then
				table.remove(selfTbl.drops, i) -- TODO not necessary to remove them
			end
		end
	end

	if #selfTbl.drops <= 0 then
		return false
	end

	return true
end

local ambientLightColor
local rainColors = {
	Color(209, 46, 46),
	Color(184, 18, 18),
	Color(187, 33, 33),
	Color(204, 1, 1)
}

function EFFECT:Render()
	local selfTbl = self:GetTable()

	render.SetMaterial(selfTbl.mat_rain)
	for i, drop in ipairs(selfTbl.drops) do
		local color
		if drop.color then
			color = drop.color
		else
			local r, g, b = rainColors[ i%(#rainColors) + 1 ]:Unpack()
			local lighting = render.ComputeLighting(drop.to, jcms.vectorUp)
			if not ambientLightColor then 
				-- bit afraid of doing this on lua startup 
				local ar, ag, ab = render.GetAmbientLightColor():Unpack()
				ambientLightColor = Vector( math.min(1, ar+0.1), math.min(1, ag+0.1), math.min(1, ab+0.1) )
			end
			lighting:Add(ambientLightColor)
			lighting.x = math.min(lighting.x, 0.8)
			lighting.y = math.min(lighting.y, 0.8)
			lighting.z = math.min(lighting.z, 0.8)
			color = Color(math.Round(r*lighting[1]), math.Round(g*lighting[2]), math.Round(b*lighting[3]))
			drop.color = color
		end

		local splash = drop.splash
		local splash2 = splash*splash
		local scale = drop.scale
		local frac = math.Clamp(drop.t/drop.tOut, 0, 1)
		color.a = 200*frac

		if splash > 0 then
			local splashVector = Vector(drop.to)
			local width, height = Lerp(splash, 5, 40)*scale, (Lerp(splash, 4, 38) - splash2*38)*scale
			splashVector.z = splashVector.z + height
			render.DrawBeam(drop.to, splashVector, width, 0.75+splash*0.25, 0, color)
		else
			local dropLength = (drop.len / drop.speed) * 24
			render.DrawBeam(drop.from, drop.to, 4*scale, Lerp(frac, 1, -dropLength), Lerp(frac, 1+dropLength, 0), color)
		end
	end
end
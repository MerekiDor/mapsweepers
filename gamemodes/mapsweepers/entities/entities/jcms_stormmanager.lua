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
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Storm Manager"
ENT.Author = "Octantis Addons"
ENT.Category = "Map Sweepers"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OTHER

ENT.rainStage = 0

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Enabled")
	self:NetworkVar("Bool", 1, "StormProgressMode") -- true: raining, false: is not
	self:NetworkVar("Float", 0, "StormProgressT1") -- timestamps for calculating power of the storm
	self:NetworkVar("Float", 1, "StormProgressT2")
end

function ENT:CalcRainStage() 
	-- This is identical to what IncrRain used to do, but synced between server and client and calculated
	-- from time given values that we know. I assume the IncrRain solution was an ad hoc one and didn't have
	-- any not-immediately-obvious behaviour. Therefore the new method should be functionally identical. -M

	local ct = CurTime()
	local t1, t2 = self:GetStormProgressT1(), self:GetStormProgressT2()

	if self:GetStormProgressMode() then
		-- Currently storming - increase from 0 to 1 over X seconds (20 by default)
		-- t1 is storm start, t2 is storm end
		local rampUpTime = math.min( (t2-t1)/2, 20 )
		return math.Clamp( math.TimeFraction( t1, t1 + rampUpTime, ct ), 0, 1 )
	else
		-- Storm's over - fade over X seconds (10 by default)
		-- t1 is storm end, t2 is next storm
		local fadeDownTime = math.min( (t2-t1)/2, 10 )
		return math.Clamp( 1 - math.TimeFraction( t1, t1 + fadeDownTime, ct ), 0, 1 )
	end
end

-- function ENT:IncrRain(delta)
-- 	local incr = (self:GetEnabled() and 0.05 or -0.1) * delta --Fade us in and out.
-- 	self.rainStage = math.Clamp(self.rainStage + incr, 0, 1)
-- 	if SERVER then print("RainStage", self.rainStage) end
-- end

if SERVER then 
	function ENT:Initialize()
		self.fogController = ents.FindByClass("env_fog_controller")[1]
		if not IsValid(self.fogController) then 
			self.fogController = ents.Create( ("env_fog_controller") )
		end
		self.fogDefaultZ = self.fogController:GetInternalVariable("farz")
	end

	function ENT:OnRemove() 
		self.fogController:SetKeyValue("farz", self.fogDefaultZ)
		jcms.rangeCap_SetSource(self, nil)
	end

	function ENT:Think()
		local rainStage = self:CalcRainStage()

		if rainStage >= 0.99 then --TODO: Not hugely efficient
			self.fogController:SetKeyValue("farz", 2500)
			jcms.rangeCap_SetSource(self, 2500)
		else
			self.fogController:SetKeyValue("farz", self.fogDefaultZ)
			jcms.rangeCap_SetSource(self, nil)
		end

		if rainStage <= 0.5 then return end 

		for i, ply in ipairs(jcms.GetAliveSweepers()) do 
			local plyPos = ply:GetPos()
			local tr = util.TraceLine({
				start = plyPos,
				endpos = plyPos + Vector(0,0,32000),
				mask = MASK_SOLID,
				filter = ply
			})

			if tr.HitSky then 
				local damageinfo = DamageInfo()
				damageinfo:SetAttacker(game.GetWorld())
				damageinfo:SetInflictor(game.GetWorld())
				damageinfo:SetDamage(3 * rainStage)
				damageinfo:SetDamageType( bit.bor(DMG_NERVEGAS) )
				damageinfo:SetReportedPosition(plyPos)
				damageinfo:SetDamagePosition(plyPos)

				ply:TakeDamageInfo(damageinfo)
			end
		end

		self:NextThink(CurTime() + 1)
		return true 
	end

	function ENT:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end
end

if CLIENT then
	ENT.mat_clouds = Material("jcms/storm/clouds") 

	function ENT:Initialize()
		-- // Audio {{{ 
			self.sound_rain1 = CreateSound(LocalPlayer(), "ambient/water/water_flow_loop1.wav")
			self.sound_rain2 = CreateSound(LocalPlayer(), "npc/headcrab/headcrab_burning_loop2.wav")

			self.sound_rain3 = CreateSound(LocalPlayer(), "ambient/water/water_run1.wav")
			--Would be better if 3 was a duplicate of 1, but we only get 1 instance of a sound per entity.

			self.sound_rain1:PlayEx(0, 60)
			self.sound_rain2:PlayEx(0, 45)
			self.sound_rain3:PlayEx(0, 120)
			self.sound_rain3:SetDSP(14) --Suboptimal, but my attempts at work-arounds didn't work.

			self.sound_wind = CreateSound(LocalPlayer(), "ambient/ambience/wind_light02_loop.wav")
			self.sound_evil = CreateSound(LocalPlayer(), "ambient/atmosphere/ambience6.wav")

			self.sound_wind:PlayEx(0, 75)
			self.sound_evil:PlayEx(0, 90)
		-- // }}}

		self.indoorFade = 0

		self.nextThunder = 0

		hook.Add("RenderScene", tostring(self), function()
			local rainStage = self:CalcRainStage()
			if rainStage <= 0 then return end 

			local data = {}
			data.fogCol = Color(125, 0, 0)
			data.fogMaxDensity = rainStage
			data.fogMode = MATERIAL_FOG_LINEAR
			data.fogStart = 0
			data.fogEnd = Lerp(rainStage, 3000, 1500)
			
			jcms.fogStack_push(data)
		end)

		hook.Add("PostDraw2DSkyBox", tostring(self), function()
			self:RenderClouds()
		end)
	end

	function ENT:CalcStormProgress()
		local f1, f2 = 0.34, 0.75 -- active phase (0.34-0.75)
		local t1, t2 = self:GetStormProgressT1(), self:GetStormProgressT2() -- timestamps
		local ct = CurTime()
		if self:GetStormProgressMode() then
			return math.Remap(ct, t1, t2, f1, f2)
		else
			return math.Remap(ct, t1, t2, f2, f1+1)%1
		end
	end

	function ENT:RenderClouds()
		-- TODO optimize and cache stuff
		local factor = self:CalcStormProgress()
		if factor <= 0 or factor >= 1 then return end

		local ct = CurTime()
		local tension1 = math.sin(math.pi*factor)
		local tension2 = math.ease.InQuart( math.sin(math.pi*factor) )
		local selfTbl = self:GetTable()
		
		local cloudColor1 = Color(Lerp(tension2, 255, 220), 0, 0, tension1*255)
		local cloudColor2 = Color(Lerp(tension1, 230, 200), 0, 0, tension2*tension1*255)
		local cloudSize1 = Lerp(tension1, 300, 100)
		local cloudSize2 = Lerp(tension2, 600, 200)
		
		local pos1 = EyePos()
		pos1.z = pos1.z + 8
		local pos2 = Vector(pos1)
		pos2.z = pos2.z + 12
		
		local windDir = selfTbl.jcms_windDir
		if not windDir then
			windDir = Angle(0, util.SharedRandom(game.GetMap(), 0, 360, jcms.util_GetCurrentWinstreak()), 0):Forward()
			selfTbl.jcms_windDir = windDir
		end
		
		pos1:Add(windDir*Lerp(factor, -cloudSize1, cloudSize1)*0.8)
		pos2:Add(windDir*Lerp(factor, -cloudSize2, cloudSize2)*0.5)

		render.SetMaterial(self.mat_clouds)
		render.DrawQuadEasy(pos2, jcms.vectorDown, cloudSize2, cloudSize2, cloudColor2, Lerp(factor, -32, 133))
		render.DrawQuadEasy(pos1, jcms.vectorDown, cloudSize1, cloudSize1, cloudColor1, Lerp(factor, 0, 73))
	end

	function ENT:OnRemove()
		hook.Remove("RenderScene", tostring(self))
		hook.Remove("PostDraw2DSkyBox", tostring(self))
	end

	function ENT:Think()
		if FrameTime() == 0 then return end --Stop us from thinking when paused
		--SetNextClientThink causes think to *stop being called entirely* after a few calls, for some reason.
		--And Think runs in the menu/when the game is paused, which causes rain effects to pile up, which is really bad.

		local rainStage = self:CalcRainStage()
		local locPly = LocalPlayer()
		local eyePos = EyePos()
		local ct = CurTime()

		-- // Particle FX {{{
			local rainFactor = math.Clamp(2 - 6.5*math.abs(self:CalcStormProgress()-0.5), 0, 1)
			local maxRainCount = Lerp(math.Clamp(math.TimeFraction(20, 60, jcms.performanceEstimate), 0, 1), 50, 170)
			
			if (rainFactor > 0) and (not self.nextRainEffects or self.nextRainEffects < ct) then
				self.nextRainEffects = ct + 0.1
				local rainCount = math.Round( math.max(rainFactor*4, math.pow(rainFactor, 8)*170) )
				
				local point = locPly:GetAimVector()
				point:Mul(400)
				point:Add(eyePos)

				local ed = EffectData()
				ed:SetOrigin(point) 
				ed:SetScale(rainCount)
				util.Effect("jcms_rain", ed)
			end
		-- // }}}

		if rainStage <= 0 then
			self.sound_rain1:ChangeVolume(0)
			self.sound_rain2:ChangeVolume(0)
			self.sound_rain3:ChangeVolume(0)
			self.sound_wind:ChangeVolume(0)
			self.sound_evil:ChangeVolume(0)
		end

		-- // Indoor fade {{{
			local tr = util.TraceLine({
				start = eyePos,
				endpos = eyePos + Vector(0,0,32000),
				mask = MASK_NPCSOLID_BRUSHONLY
			})

			local incr = (not tr.HitSky and 1) or -2
			self.indoorFade = math.Clamp(self.indoorFade + incr * FrameTime(), 0, 1)
		-- // }}}

		-- // Audio {{{
			self.sound_rain1:ChangeVolume( rainStage * 0.75 * (1 - self.indoorFade), 0 )
			self.sound_rain2:ChangeVolume( (rainStage/3) * (1 - self.indoorFade), 0 )
			self.sound_rain3:ChangeVolume( rainStage * self.indoorFade, 0 )

			--Windsound stops if we don't change its volume for a while. No idea why.
			self.sound_wind:ChangeVolume( rainStage * (1 - self.indoorFade/2) + math.Rand(-0.01,0), 0)
			self.sound_evil:ChangeVolume( rainStage, 0)
		-- // }}}

		-- // Red colormod {{{
			if rainStage > 0 then
				local intensity = math.min(rainStage * (1 - self.indoorFade*0.6), 1) * 0.666
				jcms.colormod_Hold("toxicrain", Color(64, 0, 0), intensity, 1, 2)
			end
		-- // }}}

		-- // Thunder SFX {{{
			if (self.nextThunder < ct) and (rainStage > 0) then 
				locPly:EmitSound( "ambient/atmosphere/thunder" .. math.random(1,4) .. ".wav" )
				self.nextThunder = ct + math.Rand(5, 8)
			end
		-- // }}}
	end
end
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

jcms.flashlights = jcms.flashlights or {}
jcms.flashlights_anims = jcms.flashlights_anims or {}
jcms.flashlights_cachedColor = Color(0,0,0)

hook.Add("Think", "jcms_Flashlights", function(ply)
	local me = LocalPlayer()
	local dt = FrameTime()
	local ct = CurTime()

	for ply, flashlight in pairs(jcms.flashlights) do
		if not IsValid(ply) then
			if IsValid(flashlight) then
				flashlight:Remove()
			end
			
			jcms.flashlights[ply] = nil
		end
	end

	for i, ply in player.Iterator() do
		local needsDisabling = true
		local flashlight = jcms.flashlights[ply]
		if not IsValid(flashlight) then flashlight = nil end

		if IsValid(ply) and not ply:IsDormant() and ply:Alive() and ply:GetObserverMode() == OBS_MODE_NONE 
		and not IsValid( ply:GetNWEntity("jcms_vehicle") ) and not IsValid( ply:GetVehicle() ) then
			if not flashlight then
				flashlight = ProjectedTexture()
				flashlight:SetColor( color_black )
				flashlight:SetTexture("effects/flashlight/hard")
				flashlight:Update()
				jcms.flashlights[ply] = flashlight
				jcms.flashlights_anims[ply] = 0
			end

			if not ply.__s64hash then
				ply.__s64hash = util.SHA256( ply:SteamID64() ) -- for special colors
			end
			
			local state = ply:GetNWBool("jcms_flashlight", false) and 1 or 0
			local approachDelta = dt * 16
			
			jcms.flashlights_anims[ply] = math.Approach( jcms.flashlights_anims[ply] or 0, state, approachDelta )
			local anim = jcms.flashlights_anims[ply]

			if anim > 0 then
				local ep
				local ea = ply:EyeAngles()

				if (ply == me) and (not ply:ShouldDrawLocalPlayer()) then
					flashlight:SetNearZ(4)
					ep = ply:EyePos()
					
					local v1 = ea:Right()
					v1:Mul(TimedCos(0.12, -0.6, 0.6, 0))
					ep:Add(v1)

					local v2 = ea:Up()
					v2:Mul(-5 + TimedSin(0.24, -0.3, 0.3, 0))
					ep:Add(v2)
				else
					local attachmentId = ply:LookupAttachment("eyes")
					if attachmentId > 0 then
						flashlight:SetNearZ(9)
						local attachment = ply:GetAttachment(attachmentId)
						ep = attachment.Pos
					else
						flashlight:SetNearZ(32)
						ep = ply:EyePos()
					end
					
				end

				flashlight:SetPos(ep)
				flashlight:SetAngles(ea)
				
				do -- Setting the colour
					local pvpTeam = ply:GetNWInt("jcms_pvpTeam", -1)
					local r,g,b = 255*anim, 128*anim*anim, 128*anim*anim

					if pvpTeam == 1 then
						r,g,b = 255*anim, 40*anim*anim, 40*anim*anim
					elseif pvpTeam == 2 then
						r,g,b = 255*anim, 200*anim*anim, 40*anim*anim
					else
						-- Default logic.
						local faction = jcms.playerfactions_players[ ply.__s64hash ]
						if faction == "rgg" then
							r,g,b = 180*anim*anim, 64*anim*anim, 255*anim
						elseif faction == "mafia" then
							r,g,b = 250*anim*anim, 207*anim*anim, 121*anim
						end
					end

					jcms.flashlights_cachedColor:SetUnpacked(r, g, b)
					flashlight:SetColor(jcms.flashlights_cachedColor)
				end

				flashlight:SetFarZ(Lerp(anim, 1320, 1500))
				flashlight:SetFOV(Lerp(anim, 54, 64))
				flashlight:Update()
				needsDisabling = false
			end
		end

		if needsDisabling and flashlight and flashlight:GetFarZ() > 0 then
			flashlight:SetFarZ(0)
			flashlight:Update()
			flashlight:SetColor(color_black)
			jcms.flashlights[ply]:Remove()
			jcms.flashlights[ply] = nil
		end
	end
end)

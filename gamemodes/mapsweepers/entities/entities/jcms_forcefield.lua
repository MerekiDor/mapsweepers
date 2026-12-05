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
ENT.PrintName = "Force Field"
ENT.Author = "Octantis Addons"
ENT.Category = "Map Sweepers"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

jcms.FORCEFIELD_TYPE_COMBINE = 0
jcms.FORCEFIELD_TYPE_JCORP = 1
jcms.FORCEFIELD_TYPE_DAMAGED = 2


function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "FieldEnabled")
	self:NetworkVar("Int", 0, "FieldHeight")
	self:NetworkVar("Int", 1, "FieldContentsMask")
	self:NetworkVar("Vector", 0, "DiffVec") -- other position of the barrier, relative to pos
	self:NetworkVar("Vector", 1, "FieldColor")
	self:NetworkVar("Int", 2, "FieldType")

	if SERVER then
		self:SetFieldContentsMask(CONTENTS_PLAYERCLIP)
		self:NetworkVarNotify("FieldEnabled", function(ent, name, old, new)
			if old ~= new then
				ent:EmitSound("outland_10.shieldwall_" .. (new and "on" or "off"))

				if self.jcms_fencePostProps then	--Called before init unfortunately
					local skin = new and 0 or 1
					for i, ent in ipairs(self.jcms_fencePostProps) do
						ent:SetSkin(skin)
					end
				end
			end
		end)
	end
end

function ENT:Initialize()
	if CLIENT then
		self:RebuildRenderMesh()
	end

	if SERVER then
		self.jcms_fencePostProps = {}
		self:RebuildCollisionMesh()
		self:SetFieldColor(Vector(1,1,1))
		self:SetFieldType(jcms.FORCEFIELD_TYPE_COMBINE)
	end
end

function ENT:TestCollision(startpos, delta, isbox, extents, mask)
	if self:GetFieldEnabled() then
		return bit.band(mask, self:GetFieldContentsMask()) > 0
	else
		return false
	end
end

if SERVER then
	function ENT:SetupForceField(v1, v2, height)
		self:SetPos(v1)
		self:SetDiffVec(v2 - v1)
		self:SetFieldHeight(height)
		self:SetFieldEnabled(true)
	end

	function ENT:RebuildCollisionMesh()
		local v1b = Vector(0, 0, 0)
		local v2b = self:GetDiffVec()
		local height = self:GetFieldHeight()
		local heightVector = self:GetAngles():Up()
		heightVector:Mul(height)
		local v1t = v1b + heightVector
		local v2t = v2b + heightVector
		
		local tallVector = (v1t-v1b)
		local wideVector = (v1b-v2b)
		local normal = tallVector:Cross(wideVector)
		normal:Normalize()

		local points = {}
		for i, v in ipairs { v1b, v2b, v1t, v2t } do
			table.insert(points, v - normal)
			table.insert(points, v + normal)
		end

		self:PhysicsInitConvex(points)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_VPHYSICS)
		self:EnableCustomCollisions(true)

		local physObj = self:GetPhysicsObject()
		if IsValid(physObj) then
			physObj:EnableMotion(false)
		end
	end

	function ENT:Touch(ent)
		if type(self.jcms_OnTouch) == "function" then
			self:jcms_OnTouch(ent)
		end
	end
end

if CLIENT then
	ENT.mat = Material("effects/combineshield/comshieldwall3")
	ENT.mat_white = Material("effects/combineshield/comshieldwall") --Colourable version

	function ENT:Think()
		-- TODO sound
		--combine.sheild_loop
		--combine.sheild_touch
	end

	function ENT:RebuildRenderMesh()
		if self.jcms_forceFieldMesh and self.jcms_forceFieldMesh:IsValid() then
			self.jcms_forceFieldMesh:Destroy()
		end

		local v1b = self:GetPos()
		local v2b = self:GetDiffVec()
		v2b:Add(v1b)
		local height = self:GetFieldHeight()
		local heightVector = self:GetAngles():Up()
		heightVector:Mul(height)
		local v1t = v1b + heightVector
		local v2t = v2b + heightVector
		
		local tallVector = (v1t-v1b)
		local wideVector = (v1b-v2b)
		local normal1 = tallVector:Cross(wideVector)
		normal1:Normalize()
		normal2 = -normal1

		local res = 64
		local resU = wideVector:Length()/res
		local resV = tallVector:Length()/res

		local m = Mesh("effects/combineshield/comshieldwall")
		m:BuildFromTriangles({
			-- Side 1
				{ pos = v1b, normal = normal1, u = 0, v = resV },
				{ pos = v1t, normal = normal1, u = 0, v = 0 },
				{ pos = v2t, normal = normal1, u = resU, v = 0 },
				--
				{ pos = v1b, normal = normal1, u = 0, v = resV },
				{ pos = v2t, normal = normal1, u = resU, v = 0 },
				{ pos = v2b, normal = normal1, u = resU, v = resV },
			-- Side 2
				{ pos = v2t, normal = normal2, u = 0, v = 0 },
				{ pos = v1t, normal = normal2, u = resU, v = 0 },
				{ pos = v1b, normal = normal2, u = resU, v = resV },
				--
				{ pos = v2b, normal = normal2, u = 0, v = resV },
				{ pos = v2t, normal = normal2, u = 0, v = 0 },
				{ pos = v1b, normal = normal2, u = resU, v = resV }
		})
		self.jcms_forceFieldMesh = m

		do
			local x1, y1, z1 = v1b:Unpack()
			local x2, y2, z2 = v2t:Unpack()
			local pad = 4

			self:SetRenderBoundsWS(
				Vector( math.min(x1, x2) - pad, math.min(y1, y2) - pad, math.min(z1, z2) - pad ),
				Vector( math.max(x1, x2) + pad, math.max(y1, y2) + pad, math.max(z1, z2) + pad )
			)
		end
	end
	
	function ENT:DrawTranslucent()
		local selfTbl = self:GetTable()
		if not selfTbl.GetFieldEnabled(self) then return end
		
		local m = selfTbl.jcms_forceFieldMesh
		if m == nil then
			selfTbl.RebuildRenderMesh(self)
		end

		if m and m:IsValid() then
			local mat = self:GetFieldType() == jcms.FORCEFIELD_TYPE_COMBINE and self.mat or self.mat_white
			
			local oldCol = mat:GetVector("$color") --This probably isn't the most performant method, but it works.
			mat:SetVector("$color", self:GetFieldColor())
				render.SetMaterial(mat)
				m:Draw()
			mat:SetVector("$color", oldCol)
		end
	end
end
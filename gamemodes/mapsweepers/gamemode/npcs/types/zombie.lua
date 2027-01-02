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

-- // Zombie-Specific Functions {{{
	function jcms.npc_SlowZombieThink(npc) --Slow zombies get "sped up" when ridiculously far and out of sight.
		--Game was never really designed for this many players, zombie missions in particular end up feeling very empty with 16 people. This should help.
		local swpCountReduce = math.max(#team.GetPlayers(1) - 6, 0) * 250

		if npc:GetPathDistanceToGoal() > 500 then
			local npcPos = npc:WorldSpaceCenter()
			local npcNextPos = npc:GetCurWaypointPos()

			if #jcms.GetSweepersInRange(npcNextPos, 750) > 0 then return end

			local tr = util.TraceEntityHull({
				start = npcNextPos,
				endpos = npcNextPos
			}, npc)
			if tr.Hit then return end --Don't teleport us into the goddamn wall.

			local isVisible = false
			local shouldTP = true
			local isFar = true
			for i, ply in ipairs(jcms.GetAliveSweepers()) do
				local startVisible = ply:VisibleVec( npcPos )
				local endVisible = ply:VisibleVec( npcNextPos )

				local swpEyePos = ply:EyePos()
				local maxDist = math.min((3250 - swpCountReduce)^2, jcms.rangeCap^2) --TODO: would be better if rangecap affected visibility instead, so that we didn't get the vfx
				local far = npcNextPos:DistToSqr(swpEyePos) > maxDist and npcPos:DistToSqr(swpEyePos) > maxDist --are we and our dest super far

				local visibleForThisSwp = startVisible or endVisible --are we or our destination visible

				isFar = isFar and ( not visibleForThisSwp or far ) --set far to false if we're close and can be seen
				shouldTP = shouldTP and (not visibleForThisSwp or far) --only block us if we're close and can be seen
				isVisible = isVisible or visibleForThisSwp
			end

			if shouldTP then
				npc:SetPos(npcNextPos + Vector(0,0,15))
				npc:AdvancePath()

				if isFar and isVisible then --Visual justification for far-away teleports.
					local ed = EffectData()
					ed:SetFlags(3)
					ed:SetEntity(npc)
					ed:SetOrigin(npcPos)
					util.Effect("jcms_chargebeam", ed)
				end
			end
		end

		--[[
		if npc.jcms_spreadPathing then
			if npc:GetPathDistanceToGoal() > 500 and not(npc.jcms_npcState == jcms.NPC_STATE_AINNAVIGATE) then
				jcms.npc_ainGenPath(npc, npc:GetGoalPos(), HULL_HUMAN, CAP_MOVE_GROUND)
			elseif npc:GetPathDistanceToGoal() > 0 and npc.jcms_npcState == jcms.NPC_STATE_AINNAVIGATE then
				jcms.npc_ainNavigateThink(npc, 150)
			end
		end
		--]]
	end

	function jcms.npc_MiniTank_Launch(npc, target)
		if not IsValid(npc) then return end
		if not IsValid(target) then return end

		local npcPos = npc:WorldSpaceCenter()
		local targPos = target:WorldSpaceCenter()

		local dir = npcPos - targPos
		dir:Normalize()
		dir:Add(Vector(0,0,1.5))
		dir:Mul(100)

		local moveType = target:GetMoveType()
		if moveType == MOVETYPE_VPHYSICS then
			target:GetPhysicsObject():ApplyForceCenter(Vector(0,0,100000))
			dir:Mul(target:GetPhysicsObject():GetMass())
			dir:Mul(15)
			target:GetPhysicsObject():ApplyForceCenter(-dir)
		elseif moveType == MOVETYPE_WALK or moveType == MOVETYPE_STEP then
			if target:OnGround() then
				target:SetVelocity(Vector(0,0,300))
			end

			if moveType == MOVETYPE_WALK then 
				dir:Mul(0.035)
			else --We love the source engine because it always makes sense.
				dir:Mul(-2.5)
				dir.z = -dir.z * 0.75
			end
			timer.Simple(0.1, function()
				if IsValid(target) then
					target:SetVelocity(dir)
				end
			end)
		end
	end
-- // }}}

jcms.npc_commanders["zombie"] = {
	start = function(c)
		c.nextRowdy = CurTime() + 10

		c.hordeScore = 0
		c.nextHorde = CurTime()
	end,

	think = function(c)
		local mTime = jcms.director_GetMissionTime()
		if mTime < 7.5 then return end
		local d = jcms.director

		-- // Horde Accel {{{
			--""Resource"" used to accelerate hordes, depeletes as timer is sped up, and is replenished w/ a delay after being fully depleted.
			if c.nextHorde < CurTime() then 
				c.hordeScore = 120
				--PrintMessage( HUD_PRINTTALK, "[Zombies] Horde Accel resumed" )
			end

			if c.hordeScore > 0 then
				if d and #d.npcs < 40 then
					d.swarmNext = (d.swarmNext or mTime) - 1 --Speeding up hordes
					c.hordeScore = c.hordeScore - 1
				end
				
				--TODO: Did I do this? I'm not sure I see the point of this. The inclusion of mission time means it should essentially have no effect 90% of the time -j
				local missionData = d.missionData
				local missionTime = jcms.director_GetMissionTime()
				if missionTime >= 60 and (not d.debug) and (not missionData.evacuating) then
					local oldSwarmNext = d.swarmNext
					d.swarmNext = math.min( d.swarmNext, missionTime + 5 + #d.npcs*3 )

					c.hordScore = c.hordeScore - (oldSwarmNext - d.swarmNext)
				end

				c.nextHorde = CurTime() + 150 --New horde starts 2,5 minutes (150s) after last horde accel is exhausted

				--[[if c.hordeScore <= 0 then --DEBUG
					PrintMessage( HUD_PRINTTALK, "[Zombies] Horde Accel ended" )
				end--]]
			end
		-- // }}}

		local cTime = CurTime()
		if c.nextRowdy < cTime then --Zombies (almost) always know where you are.
			for i, npc in ipairs(d.npcs) do 
				if npc.jcms_faction == "zombie" and npc.GetEnemy and not IsValid(npc:GetEnemy()) then
					jcms.npc_GetRowdy(npc)
				end
			end
			c.nextRowdy = cTime + 10
		end

		--Improve reaction times for visible enemies (hordes will just go to the last known pos otherwise, even when the player's right next to them).
		for i, npc in ipairs(d.npcs) do 
			if npc.jcms_faction == "zombie" and npc.GetEnemy then
				local enemy = npc:GetEnemy()
				if IsValid(enemy) and npc:Visible(enemy) then 
					npc:ClearEnemyMemory() --Clear our old memory so that we can update properly / follow our target
				end
			end
		end
	end,

	flashpointSummon = function(c, flashPoint, boss)
		util.ScreenShake( flashPoint:WorldSpaceCenter(), 25, 20, 6, 25000, true)

		local filter = RecipientFilter()
		filter:AddAllPlayers()
		flashPoint:EmitSound("ambient/creatures/town_zombie_call1.wav", 140, 100, 1, CHAN_STATIC, 0, 0, filter)

		local d = jcms.director
		d.swarmNext = 0

		local upgrades = {
			["npc_zombie"] = {
				["zombie_boomer"] = 0.5,
				["zombie_poison"] = 0.4,
				["zombie_minitank"] = 0.05,
				["buff"] = 0.5
			},
			["npc_fastzombie"] = {
				["zombie_charple"] = 0.25,
				["buff"] = 1
			},
			["npc_zombine"] = {
				["buff"] = 1
			},
			["npc_poisonzombie"] = {
				["zombie_minitank"] = 1,
				["buff"] = 0.25
			}
		}

		if jcms.HasEpisodes() then
			upgrades.npc_zombie["zombie_combine"] = 1
			upgrades.npc_fastzombie["zombie_combine"] = 0.5
		end

		timer.Simple(2, function()
			local npcs = ents.FindByClass("npc_*")
			local sweepers = jcms.GetAliveSweepers()
			for i, npc in ipairs(npcs) do
				local npcClass = npc:GetClass()
				if not upgrades[npcClass] then continue end

				local upgrade = jcms.util_ChooseByWeight(upgrades[npcClass])
				if upgrade == "buff" then --Make us faster and give us a shield
					if npc:GetNWInt("jcms_sweeperShield_max", -1) == -1 then
						jcms.npc_SetupSweeperShields(npc, 25, 7, 3, Color(255,255,255))
					end

					local ed = EffectData()
					ed:SetEntity(npc)
					ed:SetMagnitude(0.1 * 512) --Interval / 512
					ed:SetScale(0) --duration
					util.Effect("jcms_teslahitboxes_dur", ed)

					local timerName = "jcms_zombie_fastThink_" .. tostring(npc:EntIndex())
					if not timer.Exists( timerName ) then 
						timer.Create(timerName, 0.05, 0, function()
							if not IsValid(npc) then
								timer.Remove(timerName)
								return
							end

							npc:SetPlaybackRate(1.5)
						end)
					end
				else --replace with better vers
					npc:Remove()
					--We replace the old npc ref with the new one for the effect.
					npc = jcms.npc_Spawn(upgrade, npc:GetPos())

					if upgrade == "zombie_minitank" then 
						npc.jcms_bounty = 45 --Keep the old cost for flashpoint ones, they're meant to be a hinderance.
					end
				end

				local ed = EffectData()
				ed:SetFlags(1)
				ed:SetEntity(npc)
				ed:SetOrigin(npc:GetPos())
				util.Effect("jcms_chargebeam", ed)
			end
		end)

		timer.Simple(2.1, function()
			npcs = ents.FindByClass("npc_*")
			for i, npc in ipairs(npcs) do
				if npc.GetEnemy then
					local enemy = npc:GetEnemy()
					if not IsValid(enemy) then
						jcms.npc_GetRowdy(npc)
					end

					enemy = npc:GetEnemy()
					if IsValid(enemy) then
						npc:NavSetGoalPos(enemy:GetPos())
					end
				end

				timer.Simple(math.Rand(0, 0.25), function()
					if not IsValid(npc) then return end

					for i=1, 3, 1 do --Advance 3 times
						if (npc.IsCurWaypointGoal and not npc:IsCurWaypointGoal()) and npc:GetPathDistanceToGoal() > 1000 then
							local npcPos = npc:WorldSpaceCenter()
							local npcNextPos = npc:GetCurWaypointPos()

							--Collision detection to stop us from teleporting into other zombies.
							local tr = util.TraceEntityHull({
								start = npcNextPos,
								endpos = npcNextPos,
								mask = MASK_NPCSOLID
							}, npc)
							if not IsValid(tr.Entity) then
								local ed = EffectData()
								ed:SetFlags(2)
								ed:SetEntity(npc)
								ed:SetOrigin(npcNextPos)
								util.Effect("jcms_chargebeam", ed)

								npc:SetPos(npcNextPos + Vector(0,0,15))
								npc:AdvancePath()
							end
						end
					end
				end)
			end

			d.swarmNext = 0
		end)
	end, 

	placePrefabs = function(c, data)
		--Place extra respawn chambers
		if data.faction == "zombie" then --We can potentially be called on non-zombie missions now.
			local function weightOverride(name, ogWeight)
				return ((name == "respawn_chamber") and 1) or 0
			end

			jcms.mapgen_PlaceNaturals(jcms.mapgen_AdjustCountForMapSize( 2 + math.ceil(1.5 * #jcms.GetLobbySweepers())), weightOverride)
		end

		--Faction prefabs
		local count = math.ceil(jcms.mapgen_AdjustCountForMapSize( 4 ) * jcms.runprogress_GetDifficulty())
		jcms.mapgen_PlaceFactionPrefabs(count, "zombie")
	end,

	--Zombies are so extreme / weird in their playstyle that our existing forms of difficulty scaling don't really play nice with them.
	--In testing evac consistently became insurmountably overwhelming with the default cooldown reduction, to the extent it accounted for almost 100% of deaths
	evacCooldownOverride = 1.1,
}

jcms.npc_types.zombie_explodingcrab = {
	faction = "zombie",

	danger = jcms.NPC_DANGER_FODDER,
    cost = 0.0375,
    swarmWeight = 0.0000001,

	class = "npc_headcrab_fast",
	bounty = 2,
	
	anonymous = true,

	portalScale = 0.5,
	postSpawn = function(npc)
		npc.jcms_dmgMult = 15
		npc.jcms_maxScaledDmg = 65
		npc:SetMaterial("models/jcms/explosiveheadcrab/body")

		local scale = Vector(1.5,1.5,1.5)
		for i=1, npc:GetBoneCount(), 1 do
			npc:ManipulateBoneScale( i-1, scale)
		end

		npc:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE_DEBRIS)

		npc.jcms_explodingCrab_despawnTimer = 0

		local timerName = "jcms_" .. tostring(npc) .. "_think" --Anonymous npcs don't get their think called by director, this is a workaround
		timer.Create(timerName, 2.5, 0, function()
			if not IsValid(npc) then 
				timer.Remove(timerName)
				return
			end

			local npcPos = npc:GetPos()
			local nearest = jcms.GetNearestSweeper(npcPos)
			if not IsValid(nearest) then return end
	
			if nearest:GetPos():DistToSqr(npcPos) > 2500^2 then
				npc.jcms_explodingCrab_despawnTimer = npc.jcms_explodingCrab_despawnTimer + 1
			end
	
			if npc.jcms_explodingCrab_despawnTimer > 25 then --If we've been >2500 units from a player for more than 25s, explode
				npc:EmitSound("NPC_Vortigaunt.Shoot")
				util.ParticleTracerEx("vortigaunt_beam", npc:WorldSpaceCenter(), npc:WorldSpaceCenter(), false, -1, -1)
				npc:Remove()
			end
		end)
	end,

	damageEffect = function(npc, target, dmgInfo)
		--Sudden/unexpected death prevention
		if target:IsPlayer() and target:Armor() <= 0 then
			local targHP = target:Health()
			local dmg = dmgInfo:GetDamage()

			--If we're above 30 we should go to 5, otherwise die
			local cap = math.max(targHP - 5, 30) 
			dmgInfo:SetDamage(math.min(cap, dmg))

		end

		-- Explosion FX {{{
			local ed = EffectData()
			ed:SetMagnitude(1.8)
			ed:SetOrigin(npc:GetPos())
			ed:SetRadius(64)
			ed:SetFlags(5)
			ed:SetColor( jcms.util_ColorIntegerFast(128, 255, 64) )
			util.Effect("jcms_blast", ed)
		-- // }}}

		npc:Remove()
	end,

	takeDamage = function(npc, dmg)
		local attacker = dmg:GetAttacker()
		local inflictor = dmg:GetInflictor()
		if not npc:IsOnGround() and jcms.team_JCorp(attacker) and jcms.util_IsStunstick(inflictor) then
			dmg:ScaleDamage(10)
			local fromPos = npc:WorldSpaceCenter()

			local newDmg = DamageInfo()
			newDmg:SetDamage(22)
			newDmg:SetDamageType( bit.bor(DMG_CRUSH, DMG_DISSOLVE) )
			newDmg:SetReportedPosition(fromPos)
			newDmg:SetAttacker(attacker)
			newDmg:SetInflictor(npc)
			newDmg:SetDamageForce( Vector(0, 0, 128) )

			local ed = EffectData()
			ed:SetMagnitude(0.9)
			ed:SetOrigin(fromPos)
			ed:SetRadius(84)
			ed:SetFlags(5)
			ed:SetColor( jcms.util_ColorIntegerFast(128, 200, 64) )
			util.Effect("jcms_blast", ed)

			npc:EmitSound("NPC_Vortigaunt.Shoot")
			for i, tg in ipairs( ents.FindInCone(fromPos, attacker:EyeAngles():Forward(), 512, 0.1 ) ) do
				if jcms.team_GoodTarget(tg) and jcms.team_NPC(tg) then
					local pos = tg:WorldSpaceCenter()
					newDmg:SetDamagePosition(pos)
					tg:TakeDamageInfo(newDmg)

					util.ParticleTracerEx("vortigaunt_beam", fromPos, pos, false, -1, -1)
				end
			end
		end
	end
}

--[[
jcms.npc_types.zombie_polyp = {
	faction = "zombie",

	danger = jcms.NPC_DANGER_STRONG,
    cost = 0.45,
    swarmWeight = 0.3,
	swarmLimit = 1,

	class = "npc_jcms_zombiepolyp",
	bounty = 50,

	portalScale = 0.5,

	anonymous = true, --Don't contribute to the softcap / director.
	isStatic = true, 

	postSpawn = function(npc)
		npc.jcms_ignoreStraggling = true

		if not jcms.director then return end

		local npcPos = npc:GetPos()
		local ply, closestDist = jcms.GetNearestSweeper(npcPos)

		if closestDist < npc:GetCloudRange() then
			local plyArea = jcms.director.playerAreas[ply]
			local zone
			if plyArea then
				local zID = jcms.mapgen_ZoneDict()[plyArea]
				zone = jcms.mapgen_ZoneList()[zID]
			end
			if not zone then
				local zList = jcms.mapgen_ZoneList()
				zone = zList[math.random(#zList)]
			end

			local positions = {}
			for i, v in ipairs(jcms.GetAliveSweepers()) do
				table.insert(positions, v:GetPos())
			end

			local validZones = jcms.director_GetAreasAwayFrom(zone, positions, npc:GetCloudRange(), math.huge)
			table.Shuffle(validZones)

			if #validZones == 0 then
				return
			end

			for i, area in ipairs(validZones) do
				local centre = area:GetCenter()
					
				--Ensure we aren't teleporting into another npc.
				local upV = Vector(0,0,15)
				local tr = util.TraceEntityHull({
					start = centre + upV,
					endpos = centre + upV
				}, npc)

				if not tr.Hit then --Free-space found
					npc:SetPos(centre)
					break
				end
			end
		end

		local centre = npc:WorldSpaceCenter()
		local upTr = util.TraceLine({
			start = centre,
			endpos = centre + Vector(0,0,32768),
			mask = MASK_NPCSOLID_BRUSHONLY
		})

		if not upTr.HitSky then 
			npc:SetCloudRange(npc:GetCloudRange() * 0.60)
		end
	end,

	check = function(director)
		--These can technically spawn infinitely, and have a performance impact, so we need to cap them.
		return jcms.npc_capCheck("npc_jcms_zombiepolyp", 12)
	end
}--]]

jcms.npc_types.zombie_creep = {
	faction = "zombie",
	noArenaMode = true,

	danger = jcms.NPC_DANGER_STRONG,
	suppressSwarmPortalEffect = true,
    cost = 0.15,
    swarmWeight = 0.3,
	swarmLimit = 4,

	class = "npc_jcms_zombiecreep",
	bounty = 25,

	anonymous = true, --Don't contribute to the softcap / director.
	isStatic = true,

	airUnit = true,
	
	check = function() return false end --Stop us from spawning naturally
}

-- Naturally spawning version of creep (relocate on spawn)
jcms.npc_types.zombie_creep_natural = table.Copy(jcms.npc_types.zombie_creep)
jcms.npc_types.zombie_creep_natural.preSpawn = function(npc)
	-- Teleport to somewhere away from sweepers.
	local positions = {}
	for i, v in ipairs(jcms.GetAliveSweepers()) do
		table.insert(positions, v:GetPos())
	end

	local validZones = jcms.director_GetAreasAwayFrom(jcms.mapgen_MainZone(), positions, 1000, 3000)
	if #validZones == 0 then return end

	npc:SetPos( validZones[math.random(#validZones)]:GetCenter() )
end
jcms.npc_types.zombie_creep_natural.check = nil


--[[
jcms.npc_types.zombie_creeper = {
	faction = "zombie",
	noArenaMode = true,

	danger = jcms.NPC_DANGER_STRONG,
    cost = 0.075,
    swarmWeight = 0.2,
	swarmLimit = 4,

	class = "npc_jcms_creeper",
	bounty = 15,
}--]]


jcms.npc_types.zombie_husk = {
	portalSpawnWeight = 2,
	faction = "zombie",

	danger = jcms.NPC_DANGER_FODDER,
    cost = 0.225,
    swarmWeight = 1,

	class = "npc_zombie",
	bounty = 15,

	postSpawn = function(npc)
		local hp = math.ceil(npc:GetMaxHealth()*1.5)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		npc.jcms_dmgMult = 4

		jcms.npc_setupNPCAINNav(npc)

		-- 9-12 torso
		--45 - 47 head/crab(?)

		local totalRand = 45
		for i=9, 12 do
			local rand = math.Rand(0, totalRand)
			totalRand = math.max(totalRand - rand, 0)
			npc:ManipulateBoneAngles(i, AngleRand(-rand, rand), true)
		end

		
		local timerName = "jcms_zombieHusk_fastThink" .. tostring(npc:EntIndex())
		timer.Create(timerName, 0.05, 0, function()
			if not IsValid(npc) then
				timer.Remove(timerName)
				return
			end
			
			local enemy = npc:GetEnemy()
			if not IsValid(enemy) then return end


			local sched = npc:GetCurrentSchedule()
			if npc:WorldSpaceCenter():DistToSqr(enemy:WorldSpaceCenter()) < 70^2 then
				if not(sched == 140 or sched == 103) then
					npc:SetSchedule(SCHED_MELEE_ATTACK1)
				else
					npc:SetPlaybackRate(1.2)
				end
			end
		end)
	end,

	takeDamage = function(npc, dmg)
		if bit.band(dmg:GetDamageType(), bit.bor(DMG_BLAST_SURFACE, DMG_BLAST)) > 0 then
			dmg:ScaleDamage(0.5)

			local dist = npc:GetPos():Distance(dmg:GetDamagePosition())
			local distScale = math.min(125/dist, 1)^1.33

			dmg:ScaleDamage(distScale)
		end
	end,

	think = function(npc) 
		jcms.npc_SlowZombieThink(npc)
	end
}

jcms.npc_types.zombie_fast = {
	portalSpawnWeight = 1,
	faction = "zombie",

	danger = jcms.NPC_DANGER_FODDER,
    cost = 0.525,
    swarmWeight = 0.6,

	class = "npc_fastzombie",
	bounty = 30,

	postSpawn = function(npc)
		local hp = math.ceil(npc:GetMaxHealth()*1.25)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		npc.jcms_dmgMult = 4

		npc.jcms_forceLeaped = false
		npc.jcms_nextForceLeap = CurTime() + 10
	end,

	think = function(npc)
		local enemy = npc:GetEnemy()
		local cTime = CurTime()

		--Leaping
		if npc:IsOnGround() and IsValid(enemy) and npc.jcms_nextForceLeap < cTime then
			local npcPos = npc:GetPos()
			local enemyPos = enemy:GetPos()
			local height = enemyPos.z - npcPos.z
			
			--Leap at dropships
			if IsValid(enemy:GetNWEntity("jcms_vehicle")) and npc:Visible(enemy:GetNWEntity("jcms_vehicle")) then

				--We're beyond our usual max height
				if height > 128 and height < 850 then
					npc:SetSchedule(SCHED_RANGE_ATTACK1)
					npc.jcms_forceLeaped = true
					npc.jcms_nextForceLeap = cTime + 4

					--Give us extra vertical velocity to clear the gap
					timer.Simple(0.25, function()
						if not IsValid(npc) then return end

						--This adds velocity rather than setting it
						npc:SetVelocity(Vector(0,0,height + 128 + math.Rand(-100, 100)))
					end)
				end
			else
				--Force leaps at close players.
				if height < 128 and enemyPos:DistToSqr(npcPos) < 350^2 then
					npc:SetSchedule(SCHED_RANGE_ATTACK1)
					npc.jcms_forceLeaped = true
					npc.jcms_nextForceLeap = cTime + 4
				end
			end
		end
				
		--We seem to get stuck in the leaping state even after we've landed, this fixes that
		local curSched = npc:GetCurrentSchedule()
		if npc.jcms_forceLeaped and (curSched == 181 or curSched == 183) then
			npc:SetSchedule(SCHED_CHASE_ENEMY)
		end
	end,

	takeDamage = function(npc, dmg)
		if bit.band(dmg:GetDamageType(), bit.bor(DMG_BLAST_SURFACE, DMG_BLAST)) > 0 then
			local dist = npc:GetPos():Distance(dmg:GetDamagePosition())
			local distScale = math.min(125/dist, 1)^1.33

			dmg:ScaleDamage(distScale)
		end
	end,
}

jcms.npc_types.zombie_crawler = {
	faction = "zombie",

	danger = jcms.NPC_DANGER_FODDER,
    cost = 0.225,
    swarmWeight = 0.35,

	class = "npc_fastzombie_torso",
	bounty = 18,

	postSpawn = function(npc)
		local hp = math.ceil(npc:GetMaxHealth()*1.5)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		npc.jcms_dmgMult = 5

		npc.jcms_DontCollideWithNPCs = true
		npc:SetCustomCollisionCheck(true)
	end,
	
	takeDamage = function(npc, dmg)
		if bit.band(dmg:GetDamageType(), bit.bor(DMG_BLAST_SURFACE, DMG_BLAST)) > 0 then
			local dist = npc:GetPos():Distance(dmg:GetDamagePosition())
			local distScale = math.min(125/dist, 1)^1.33

			dmg:ScaleDamage(distScale)
		end
	end,
}

jcms.npc_types.zombie_poison = {
	portalSpawnWeight = 0.8,
	portalScale = 1.1,
	faction = "zombie",

	danger = jcms.NPC_DANGER_STRONG,
    cost = 0.675,
    swarmWeight = 0.45,

	class = "npc_poisonzombie",
	bounty = 35,

	postSpawn = function(npc)
		local hp = math.ceil(npc:GetMaxHealth()*1.4)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		npc.jcms_dmgMult = 5

		jcms.npc_setupNPCAINNav(npc)
	end,

	takeDamage = function(npc, dmg)
		if bit.band(dmg:GetDamageType(), bit.bor(DMG_BLAST_SURFACE, DMG_BLAST)) > 0 then
			dmg:ScaleDamage(0.5)
			
			local dist = npc:GetPos():Distance(dmg:GetDamagePosition())
			local distScale = math.min(125/dist, 1)^1.33

			dmg:ScaleDamage(distScale)
		end
	end,

	think = jcms.npc_SlowZombieThink
}

jcms.npc_types.zombie_minitank = {
	--This enemy kinda sucks. They are like *vaguely* interesting enough to be used as a niche thing, though.
	--They are used as extra enemies to improve flashpoint-swarms, and as a fall-back """Boss""" for when there are too many spawners.
	portalScale = 1.1,
	faction = "zombie",

	danger = jcms.NPC_DANGER_BOSS, --Originally STRONG, but I'm using this as a fallback for if there's too many spawners now.
    cost = 0.525,
    swarmWeight = 0.0000000001, --0.3,

	class = "npc_poisonzombie",
	bounty = 225, --If the match has gone on this long it's honestly probably a good idea to just start giving people more cash.

	preSpawn = function(npc)
		npc:SetSaveValue("m_nCrabCount", 0)
	end,

	postSpawn = function(npc)
		npc.jcms_ignoreStraggling = true
		jcms.npc_setupNPCAINNav(npc)

		local hp = math.ceil(npc:GetMaxHealth()*2.75)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		npc.jcms_dmgMult = 10
		npc.jcms_maxScaledDmg = 90

		npc:SetSaveValue("m_nCrabCount", 0)
		npc:SetBloodColor(DONT_BLEED)
		npc:CapabilitiesAdd(CAP_SKIP_NAV_GROUND_CHECK) --NOTE: Unsure if this does what I think it does. I was looking for something
		--that'd stop them from trying to navigate around friendlies and just navigate *through* them instead. This *seems* to do that.

		local chestScale = Vector(1.25, 1.25, 1.25)
		for i=1, 5, 1 do
			npc:ManipulateBoneScale( i-1, chestScale)
		end

		local scale = Vector(1.75,1.75,1.75)
		for i=5, 32, 1 do
			npc:ManipulateBoneScale( i-1, scale)
		end

		npc:ManipulateBoneScale(4, jcms.vectorOne / 1.25)

		for i=2, 6, 1 do
			npc:SetBodygroup( i, 0 )
		end

		npc:SetModelScale(1.25, 0)

		local timerName = "jcms_zombie_fastThink_" .. tostring(npc:EntIndex())
		timer.Create(timerName, 0.05, 0, function()
			if not IsValid(npc) then
				timer.Remove(timerName)
				return
			end

			if npc:GetCurrentSchedule() == 103 then
				npc:SetPlaybackRate(1.25)
			else
				npc:SetPlaybackRate(0.9)
			end
		end)
		
		npc.lastPhraseTime = CurTime()
		
		npc:SetNWString("jcms_boss", "zombie_minitank")
	end,

	scaleDamage = function(npc, hitGroup, dmgInfo)
		local inflictor = dmgInfo:GetInflictor()
		if not IsValid(inflictor) then return end

		local attkVec = npc:GetPos() - inflictor:GetPos()
		attkVec.z = 0
		local attkNorm = attkVec:GetNormalized()
		local npcAng = npc:GetAngles():Forward()

		if hitGroup == 1 then  --Ignore headshots
			local effectdata = EffectData()
			effectdata:SetEntity(npc)
			effectdata:SetOrigin(dmgInfo:GetDamagePosition() - attkNorm)
			effectdata:SetStart(dmgInfo:GetDamagePosition() + attkNorm )

			effectdata:SetFlags(3)
			effectdata:SetColor(0)
			effectdata:SetScale(6)

			util.Effect("bloodspray", effectdata)
			if npc.lastPhraseTime + 0.5 < CurTime() then
				npc:EmitSound("NPC_PoisonZombie.Pain") --todo: use the original sounds instead so we can pitch shift.
				npc.lastPhraseTime = CurTime()
			end
			return
		end

		local dot = attkNorm:Dot(-npcAng)
		local angDiff = math.acos(dot)

		if angDiff < math.pi/2 then --Heavy damage resist from the front, weak from behind.
			npc:EmitSound("Dirt.BulletImpact")

			local effectdata = EffectData()
			effectdata:SetEntity(npc)
			effectdata:SetOrigin(dmgInfo:GetDamagePosition() - attkNorm)
			effectdata:SetStart(dmgInfo:GetDamagePosition() + attkNorm )
			effectdata:SetSurfaceProp(12)
			effectdata:SetDamageType(dmgInfo:GetDamageType())
			util.Effect("Impact", effectdata)

			dmgInfo:ScaleDamage(0.25) --Heavy resistance.
		end

		timer.Simple(0, function()
			if IsValid(npc) then
				npc:SetNWFloat("HealthFraction", npc:Health() / npc:GetMaxHealth())
			end
		end)
	end,

	damageEffect = function(npc, target, dmgInfo)
		jcms.npc_MiniTank_Launch(npc, target)
	end,

	takeDamage = function(npc, dmg)
		npc:SetNWFloat("HealthFraction", npc:Health() / npc:GetMaxHealth())
	end,

	--throw anim, releascrab, run, and firewalk sequences could be interesting

	think = function(npc)
		local npcPos = npc:WorldSpaceCenter()
		local fwd = npc:GetAngles():Forward()

		local tr = util.TraceHull({
			start = npcPos,
			endpos = npcPos + fwd*100,
			mins = -Vector(10,10,10),
			maxs = Vector(10,10,10),
			filter = npc --don't hit ourselves.
		})

		if IsValid(tr.Entity) and tr.Entity:IsNPC() then 
			npc:SetSchedule(SCHED_MELEE_ATTACK1)
			
			--todo: we could get npcs stuck doing this, so we probably either want rebel-jumppad style logic, or to attach a timer to them.
			timer.Simple(0.5, function()
				if not IsValid(tr.Entity) then return end
				tr.Entity:EmitSound("NPC_BaseZombie.PoundDoor")
				jcms.npc_MiniTank_Launch(npc, tr.Entity)
			end)
		end

		jcms.npc_SlowZombieThink(npc)
	end 
}

jcms.npc_types.zombie_boomer = {
	portalSpawnWeight = 0,
	faction = "zombie",

	danger = jcms.NPC_DANGER_STRONG,
    cost = 0.65,
    swarmWeight = 0.5,

	class = "npc_jcms_boomer",
	bounty = 25,

	portalScale = 1.1,

	postSpawn = function(npc)
		jcms.npc_setupNPCAINNav(npc)
	end,

	think = jcms.npc_SlowZombieThink
}

jcms.npc_types.zombie_combine = {
	portalSpawnWeight = 0.6,
	faction = "zombie",
	episodes = true,

	danger = jcms.NPC_DANGER_STRONG,
    cost = 0.9,
    swarmWeight = 0.5,

	class = "npc_zombine",
	bounty = 50,

	postSpawn = function(npc)
		local hp = math.ceil(npc:GetMaxHealth()*1.4)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)
	end,

	think = function(npc)
		jcms.npc_SlowZombieThink(npc)

		if #jcms.GetSweepersInRange(npc:GetPos(), 600) > 0 then return end
		npc:Fire("StartSprint") --Force us to run until we're closer.
	end,

	takeDamage = function(npc, dmg)
		npc:Extinguish()
		timer.Simple(0, function()
			if IsValid(npc) then
				for i, ent in ipairs(ents.FindInSphere(npc:GetAttachment( 8 ).Pos, 1)) do --8 = Grenade attach pos
					if ent:GetClass() == "npc_grenade_frag" then
						if not IsValid(ent:GetParent()) then --Don't apply if we're still in-hand
							ent:SetSaveValue("m_flDetonateTime", 2.5) --Additional grace
						end
					end
				end
			end
		end)

		if bit.band(dmg:GetDamageType(), bit.bor(DMG_BLAST_SURFACE, DMG_BLAST)) > 0 then
			local dist = npc:GetPos():Distance(dmg:GetDamagePosition())
			local distScale = math.min(125/dist, 1)^1.33

			dmg:ScaleDamage(distScale)
		end
	end,

	damageEffect = function(npc, target, dmgInfo)
		if dmgInfo:IsDamageType( DMG_BLAST, DMG_BLAST_SURFACE ) then 
			--Sudden/unexpected death prevention
			if target:IsPlayer() and target:Armor() <= 0 then
				local targHP = target:Health()
				local dmg = dmgInfo:GetDamage()
				
				--If we're above 30 we should go to 5, otherwise die
				local cap = math.max(targHP - 5, 30)
				dmgInfo:SetDamage(math.min(cap, dmg))
				--NOTE: It seems like some sort of scaling might take place after this? It reports correct amounts (i.e. capping dmg against a 40hp player to 35) but then deals substantially less than 35.
			end

			return --Don't buff grenade damage
		end

		dmgInfo:ScaleDamage(5)
	end,

	scaleDamage = function(npc, hitGroup, dmgInfo)
		if hitGroup == 1 or hitGroup == 0 then return end --Ignore headshots
		local inflictor = dmgInfo:GetInflictor() 
		if not IsValid(inflictor) then return end 

		local attkVec = npc:GetPos() - inflictor:GetPos()
		attkVec.z = 0
		local attkNorm = attkVec:GetNormalized()
		local npcAng = npc:GetAngles():Forward()

		local dot = attkNorm:Dot(-npcAng)
		local angDiff = math.acos(dot)

		if angDiff < math.pi/2 then --Heavy damage resist from the front, weak from behind.
			npc:EmitSound("SolidMetal.BulletImpact", 100, 100, 1)

			local effectdata = EffectData()
			effectdata:SetEntity(npc)
			effectdata:SetOrigin(dmgInfo:GetDamagePosition() - attkNorm)
			effectdata:SetStart(dmgInfo:GetDamagePosition() + attkNorm )
			effectdata:SetSurfaceProp(2)
			effectdata:SetDamageType(dmgInfo:GetDamageType())

			util.Effect("impact", effectdata)

			dmgInfo:ScaleDamage(0.075) --Slightly more forgiving than 0 damage.
		end
	end
}

jcms.npc_types.zombie_spirit = {
	portalSpawnWeight = 0,
	faction = "zombie",

	danger = jcms.NPC_DANGER_STRONG,
	cost = 1.5,
	swarmWeight = 0.35,

	swarmLimit = 2,

	class = "npc_jcms_spirit",
	bounty = 60,

	check = function(director)
		--Reliant on other npcs to be useful, and can end up stalling them more than helping them if too many are present.
		return jcms.npc_capCheck("npc_jcms_spirit", math.ceil(jcms.cvar_softcap:GetInt() / 15 ) )
	end
}

--[[
jcms.npc_types.zombie_latcher = {
	portalSpawnWeight = 0,
	faction = "zombie",

	danger = jcms.NPC_DANGER_STRONG,
	cost = 1,
	swarmWeight = 0.35,

	class = "npc_jcms_zombielatcher",
	bounty = 30,

	check = function(director)
		return jcms.npc_capCheck("npc_jcms_latcher", 4)
	end
}
--]]

jcms.npc_types.zombie_spawner = {
	faction = "zombie",

	danger = jcms.NPC_DANGER_BOSS,
	cost = 1.9,
	swarmWeight = 1,

	class = "npc_jcms_zombiespawner",
	bounty = 450,
	
	isStatic = true, 

	postSpawn = function(npc)
		-- // If our space is clear return early {{{
			local npcPos = npc:GetPos()
			--local upV1 = Vector(0,0,120)
			local upV2 = Vector(0,0,25)
			local tr = util.TraceEntityHull({
				start = npcPos + upV2,
				endpos = npcPos + upV2
			}, npc)

			if not tr.Hit then return end
		-- // }}}

		-- Teleport to somewhere away from sweepers.
		local positions = {}
		for i, v in ipairs(jcms.GetAliveSweepers()) do
			table.insert(positions, v:GetPos())
		end

		local validZones = jcms.director_GetAreasAwayFrom(jcms.mapgen_MainZone(), positions, 1000, 6000)
		if #validZones == 0 then return end
		table.Shuffle(validZones)

		for i, area in ipairs(validZones) do
			if area:GetSizeX() > 128 and area:GetSizeY() > 128 and jcms.mapdata.areaSkyVis[area] then
				npc:SetPos(area:GetCenter())
				break
			end
		end
	end,

	check = function(director)
		--At a certain point these reduce difficulty by muscling-out every other enemy type. We have minitanks as a fallback.
		return jcms.npc_capCheck("npc_jcms_zombiespawner", 4)
	end
}

jcms.npc_types.zombie_spewer = {
	faction = "zombie",

	danger = jcms.NPC_DANGER_BOSS,
	cost = 1.9,
	swarmWeight = 0.65,

	class = "npc_jcms_zombiespewer",
	bounty = 450,

	anonymous = true, --Don't contribute to the softcap / director.
	isStatic = true,

	check = function(director)
		--More than 3 has no effect (and I wouldn't want it to anyway, if it scaled dynamically it'd blind you eventually)
		return jcms.npc_capCheck("npc_jcms_zombiespewer", 3)
	end,

	postSpawn = function(npc)
		-- Teleport to somewhere away from sweepers.
		local positions = {}
		for i, v in ipairs(jcms.GetAliveSweepers()) do
			table.insert(positions, v:GetPos())
		end

		local validZones = jcms.director_GetAreasAwayFrom(jcms.mapgen_MainZone(), positions, 1500, 5000)
		if #validZones == 0 then return end
		table.Shuffle(validZones)

		for i, area in ipairs(validZones) do
			if area:GetSizeX() > 128 and area:GetSizeY() > 128 and jcms.mapdata.areaSkyVis[area] then
				npc:SetPos(area:GetCenter())
				break
			end
		end
	end,
}

jcms.npc_types.zombie_charple = {
	faction = "zombie",

	danger = jcms.NPC_DANGER_FODDER,
	cost = 0.3,
	swarmWeight = 0.0000001,

	class = "npc_fastzombie",
	bounty = 22,

	postSpawn = function(npc)
		npc:SetBodygroup( 1, 0 ) --Remove our headcrab
		npc:SetMaterial("models/charple/charple3_sheet")

		local hp = math.ceil(npc:GetMaxHealth()*0.5)
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		npc.jcms_dmgMult = 15

		npc:Fire("GagEnable")
		npc.jcms_charpleGurgle = CreateSound(npc, "npc/zombie_poison/pz_breathe_loop2.wav")
		npc.jcms_charpleGurgle:PlayEx(0.5, 150)
		npc.jcms_charpleGurgle:SetSoundLevel( 90 )

		npc.lastPhraseTime = CurTime()

		npc:CallOnRemove( "jcms_charple_stopsound", function()
			npc.jcms_charpleGurgle:Stop()
		end)

		npc.jcms_maxScaledDmg = 65

		npc.jcms_charpleDeathTime = CurTime() + 50

		npc.jcms_nextForceLeap = CurTime() + 7.5
	end,

	think = function(npc)
		if npc:Health() <= 0 then return end

		-- // Accelerate our breathing the closer we are to a player. {{{ 
			local npcPos = npc:GetPos()
			local dist = math.huge
			for i, ply in ipairs(jcms.GetAliveSweepers()) do
				local newDist = ply:GetPos():Distance(npcPos)
				dist = ((newDist < dist) and newDist) or dist
			end

			local soundPlaying = npc.jcms_charpleGurgle:IsPlaying()
			if dist > 3000 and soundPlaying then
				npc.jcms_charpleGurgle:Stop()
			elseif not soundPlaying then
				npc.jcms_charpleGurgle:Play()
			end

			local soundPitch = Lerp((dist -50)/600, 200, 140)
			npc.jcms_charpleGurgle:ChangePitch(soundPitch, 0.1)
		-- // }}}

		-- // Bandaid for charples frequently getting stuck {{{
			--If a charple's alive for >50s, and isn't visible, we kill it.
			--This should most-often mean they're stuck in a corner somewhere. It'll get a couple normal ones, but that's a worthwhile sacrifice.

			if npc.jcms_charpleDeathTime < CurTime() then 
				local isVisible = false
				for i, ply in ipairs(jcms.GetAliveSweepers()) do 
					isVisible = isVisible or ply:Visible(npc)
				end

				if isVisible then
					npc.jcms_charpleDeathTime = CurTime() + 20 
				else
					npc:TakeDamage(npc:GetMaxHealth())
				end
			end
		-- // }}}

		-- // Fast Zombie Dropship leaping behaviour
			local cTime = CurTime()
			local enemy = npc:GetEnemy()

			--Leaping
			if npc:IsOnGround() and IsValid(enemy) and npc.jcms_nextForceLeap < cTime then
				local npcPos = npc:GetPos()
				local enemyPos = enemy:GetPos()
				local height = enemyPos.z - npcPos.z
				
				--Leap at dropships
				if IsValid(enemy:GetNWEntity("jcms_vehicle")) and npc:Visible(enemy:GetNWEntity("jcms_vehicle")) then
	
					--We're beyond our usual max height
					if height > 128 and height < 850 then
						npc:SetSchedule(SCHED_RANGE_ATTACK1)
						npc.jcms_forceLeaped = true
						npc.jcms_nextForceLeap = cTime + 5
	
						--Give us extra vertical velocity to clear the gap
						timer.Simple(0.25, function()
							if not IsValid(npc) then return end
	
							--This adds velocity rather than setting it
							npc:SetVelocity(Vector(0,0,height + 128 + math.Rand(-100, 100)))
						end)
					end
				else
					--Force leaps at close players.
					if height < 128 and enemyPos:DistToSqr(npcPos) < 200^2 then
						npc.jcms_nextForceLeap = cTime + 5
						npc:EmitSound("npc/headcrab_poison/ph_scream" .. tostring(math.random(1,3)) .. ".wav", 75, math.random(70,80))

						timer.Simple(0.25, function()
							npc:SetSchedule(SCHED_RANGE_ATTACK1)
							npc.jcms_forceLeaped = true
						end)
					end
				end
			end

			--We seem to get stuck in the leaping state even after we've landed, this fixes that
			local curSched = npc:GetCurrentSchedule()
			if npc.jcms_forceLeaped and (curSched == 181 or curSched == 183) then
				npc:SetSchedule(SCHED_CHASE_ENEMY)
			end
		-- // }}}
	end,

	takeDamage = function(npc, dmg)
		local elapsed = CurTime() - npc.lastPhraseTime

		if elapsed > 0.5 then
			local dmgSound = "npc/headcrab_poison/ph_wallpain" .. tostring(math.random(1,3)) .. ".wav"
			npc:EmitSound(dmgSound, 75, 80)
			npc.lastPhraseTime = CurTime()
		end

		if bit.band(dmg:GetDamageType(), bit.bor(DMG_BLAST_SURFACE, DMG_BLAST)) > 0 then			
			local dist = npc:GetPos():Distance(dmg:GetDamagePosition())
			local distScale = math.min(125/dist, 1)^1.33

			dmg:ScaleDamage(distScale)
		end

		--Remove our headcrab after we die. (also stops our gurgle)
		local ent = npc
		timer.Simple(0, function()
			if IsValid(ent) and ent:Health() <= 0 then
				npc.jcms_charpleGurgle:Stop()

				for i, v in ipairs(ents.FindInSphere(ent:GetBonePosition(40), 0.01)) do
					if v:GetClass() == "npc_headcrab_fast" then
						v:Remove()
					end
				end

				if (ent.jcms_upgradeLevel or 0) >= 2 then
					--TODO: SFX

					local nearest, dist = jcms.GetNearestSweeper(npc:GetPos())
					local dur = dist < 100 and 2 or 3

					local ed = EffectData()
					ed:SetMagnitude(dur)
					ed:SetOrigin(ent:GetPos())
					ed:SetNormal(ent:GetAngles():Up())
					ed:SetRadius(65)
					ed:SetFlags(3)
					ed:SetColor(jcms.util_ColorInteger(Color(25,25,25)))
					util.Effect("jcms_blast", ed)

					if jcms.smokeScreens then
						table.insert(jcms.smokeScreens, { pos = ent:WorldSpaceCenter(), rad = 50, expires = CurTime() + (dur-1) }) 
					end
				end
			end
		end)
	end
}

jcms.npc_types.zombie_barnacle = {
	faction = "zombie",
	noArenaMode = true,

	danger = jcms.NPC_DANGER_FODDER,
	cost = 0.2,
	swarmWeight = 0.0000001,

	class = "npc_barnacle",
	bounty = 25,

	anonymous = true,
	isStatic = true, 
	airUnit = true, --Stop us from receiving the in-air bonus

	preSpawn = function(npc)
		-- Stick us to the ceiling
		local tr = util.TraceEntityHull({
			start = npc:GetPos(),
			endpos = npc:GetPos() + Vector(0,0,32768)
		}, npc)
		if not tr.Hit or tr.HitSky or not tr.HitWorld then
			npc:Remove()
			return
		end

		npc:SetPos(tr.HitPos - jcms.vectorUp * 2)
	end,

	postSpawn = function(npc)
		--Technically unnecessary because anonymous already means we don't have director logic applied to us.
		npc.jcms_ignoreStraggling = true

		local hp = npc:GetMaxHealth() * 10
		npc:SetMaxHealth(hp)
		npc:SetHealth(hp)

		timer.Simple(0, function() --(Unreliable?) fix to us not attacking players
			if not IsValid(npc) then return end
			npc:Activate()
			npc:TakeDamage(0) --Awesome!11!
		end)

		npc.jcms_signalName = "npc_barnacle"
	end,

	check = function() return false end --Stop us from spawning naturally
}

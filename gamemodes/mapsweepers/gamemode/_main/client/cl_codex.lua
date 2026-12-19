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

-- Entries {{{
	-- entries

	-- ===== !!! TRANSLATION NOTE !!! =====
	-- GMod only allows localization strings as long as 4000 bytes long. Some languages have more than 1 byte per symbol
	-- (e.g. Russian uses 2 bytes per character, Chinese uses 3 bytes per character) and because of this the entries may not fit.

	-- In case you want to split a codex entry because it is over the 4000 character limit imposed by gmod,
	-- add extra localization keys with a _pt2, _pt3, ... suffix to them. (pt stands for "part")

	-- E.g. if '#jcms.codex_jcms' turns out to be too long in your language, split the entry
	-- by adding both '#jcms.codex_jcms' and '#jcms.codex_jcms_pt1' (and so on, in case you need more).
	-- They will get merged automatically.

	jcms.codex = {
		{
			level = 1,
			name = "#jcms.codex_jcms_name",
			text = "#jcms.codex_jcms"
		},

		{
			level = 4,
			name = "#jcms.codex_ourmission_name",
			text = "#jcms.codex_ourmission"
		},
		
		{
			level = 7,
			name = "#jcms.codex_factions_name",
			pages = { 
				"#jcms.codex_factions1", 
				"#jcms.codex_factions2",
				"#jcms.codex_factions3"
			}
		},

		{
			level = 10,
			name = "#jcms.codex_gambling_name",
			text = "#jcms.codex_gambling"
		},

		{
			level = 12,
			name = "#jcms.codex_metals_name",
			pages = { 
				"#jcms.codex_metals1", 
				"#jcms.codex_metals2", 
				"#jcms.codex_metals3", 
				"#jcms.codex_metals4"
			}
		},

		{
			level = 16,
			name = "#jcms.codex_sweepers_name",
			text = "#jcms.codex_sweepers",
			wip = true,
		},

		{
			level = 21,
			name = "#jcms.codex_jcorparmy_name",
			text = "#jcms.codex_jcorparmy",
			wip = true,
		},

		{
			level = 23,
			name = "#jcms.codex_clerks_name",
			text = "#jcms.codex_clerks"
		},

		{
			level = 25,
			name = "#jcms.codex_npcs_name",
			text = "#jcms.codex_npcs"
		},

		{
			level = 29,
			name = "#jcms.codex_respawnsystem_name",
			text = "#jcms.codex_respawnsystem"
		},

		{
			level = 31,
			name = "#jcms.codex_jenergy_name",
			text = "#jcms.codex_jenergy"
		},

		{
			level = 36,
			name = "#jcms.codex_theevent_name",
			text = "#jcms.codex_theevent"
		}
	}

	-- logs
	jcms.codex_logsUnlocked = jcms.codex_logsUnlocked or {} -- key: id, value: true
	-- TODO save unlocked logs
	jcms.codex_logs = {
		{
			unlock_id = "habitat",
			name = "#jcms.codexlogs_habitat_name",
			text = "#jcms.codexlogs_habitat"
		},

		{
			unlock_id = "spacemining",
			name = "#jcms.codexlogs_spacemining_name",
			text = "#jcms.codexlogs_spacemining"
		},

		{
			unlock_id = "fantlions",
			name = "#jcms.codexlogs_fantlions_name",
			text = "#jcms.codexlogs_fantlions"
		},

		{
			unlock_id = "firstdayonthejob",
			name = "#jcms.codexlogs_firstdayonthejob_name",
			text = "#jcms.codexlogs_firstdayonthejob"
		},

		{
			unlock_id = "shackincident",
			name = "#jcms.codexlogs_shackincident_name",
			text = "#jcms.codexlogs_shackincident"
		},

		{
			unlock_id = "directiveupdated",
			name = "#jcms.codexlogs_directiveupdated_name",
			text = "#jcms.codexlogs_directiveupdated"
		},

		{
			unlock_id = "lightbeams",
			name = "#jcms.codexlogs_lightbeams_name",
			text = "#jcms.codexlogs_lightbeams"
		},

		{
			unlock_id = "resident",
			name = "#jcms.codexlogs_resident_name",
			text = "#jcms.codexlogs_resident"
		},

		{
			unlock_id = "shields",
			name = "#jcms.codexlogs_shields_name",
			text = "#jcms.codexlogs_shields"
		},

		{
			unlock_id = "bubblemantle",
			name = "#jcms.codexlogs_bubblemantle_name",
			text = "#jcms.codexlogs_bubblemantle"
		},

		{
			unlock_id = "tombstone",
			name = "#jcms.codexlogs_tombstone_name",
			text = "#jcms.codexlogs_tombstone"
		},

		{
			unlock_id = "norelease",
			name = "#jcms.codexlogs_norelease_name",
			text = "#jcms.codexlogs_norelease"
		},

		{
			unlock_id = "gasstation",
			name = "#jcms.codexlogs_gasstation_name",
			text = "#jcms.codexlogs_gasstation"
		}
	}

	-- outdated (pre-v1.2) entries
	jcms.codex_legacy = {
		{ 
			level = 1,
			name = "#jcms.codexlegacy_jcms_name",
			text = "#jcms.codexlegacy_jcms"
		},

		{
			level = 4,
			ooc = true,
			name = "#jcms.codexlegacy_world_name",
			text = "#jcms.codexlegacy_world"
		},
		
		{
			level = 7,
			ooc = true,
			name = "#jcms.codexlegacy_factions_name",
			pages = { 
				"#jcms.codexlegacy_factions1", 
				"#jcms.codexlegacy_factions2", 
				"#jcms.codexlegacy_factions3", 
				"#jcms.codexlegacy_factions4"
			}
		}
	}

-- }}}

-- Unlocking logs {{{

	function jcms.codex_UnlockLog(id)
		jcms.codex_logsUnlocked[ id ] = true
	end

	function jcms.codex_GetUnlockedLogs()
		local unlocked = {}

		for i, cdx in ipairs(jcms.codex_logs) do
			if jcms.codex_logsUnlocked[ cdx.unlock_id ] then
				table.insert(unlocked, cdx)
			end
		end

		return unlocked
	end

	function jcms.codex_UnlockRandomLog()
		local locked = {}

		for i, cdx in ipairs(jcms.codex_logs) do
			if not jcms.codex_logsUnlocked[ cdx.unlock_id ] then
				table.insert(locked, cdx)
			end
		end

		if #locked > 0 then
			local cdx = locked[ math.random(1, #locked) ]
			local unlock_id = cdx.unlock_id
			
			jcms.codex_UnlockLog(unlock_id)
			jcms.printf("Unlocked a log: '%s'", unlock_id)

			local totalCount = #jcms.codex_logs
			local unlockedCount = totalCount - #locked + 1
			local str = language.GetPhrase("jcms.codex_logdownloaded"):format( language.GetPhrase(cdx.name), unlockedCount, totalCount )
			jcms.hud_AddNotif(str, true)

			return true, unlock_id
		else
			jcms.printf("Can't unlock a log: all logs are unlocked already")
			return false
		end
	end

	jcms.codex_dataPadReadUIDs = jcms.codex_dataPadReadUIDs or {}
	function jcms.codex_DataPadInteraction(dataPadUID)
		jcms.codex_UnlockRandomLog()
		jcms.codex_dataPadReadUIDs[ dataPadUID ] = true -- clientside so that people can track which datapads *they* have interacted with
	end

	do --Save Found Logs
		local codexLogs = "mapsweepers/client/codexLogs.txt"
		hook.Add("InitPostEntity", "jcms_restoreFoundLogs", function()
			if file.Exists(codexLogs, "DATA") then
				local dataTxt = file.Read(codexLogs, "DATA")
				local dataTbl = util.JSONToTable(util.Decompress(dataTxt))

				if dataTbl and jcms.codex_logsUnlocked then
					table.Merge(jcms.codex_logsUnlocked, dataTbl, true)
				end
			end
		end)

		local function storeFoundLogs()
			if not jcms.fullyLoaded then return end
			
			local dataStr = util.Compress( util.TableToJSON(jcms.codex_logsUnlocked) )
			file.Write(codexLogs, dataStr)
		end

		hook.Add("client_disconnect", "jcms_storeFoundLogs", storeFoundLogs)
		hook.Add("ShutDown", "jcms_storeFoundLogs", storeFoundLogs)
	end
-- }}}

-- Validating entries on runtime {{{
do
	-- There's a fucking 4,000 character limit so we have to make sure no entries spill over that.
	local limit = 4000
	local limit_warn = 3800

	local function validate_str(key, namekey, pageindex)
		local str = language.GetPhrase(key)
		local name = language.GetPhrase(namekey)

		if pageindex then
			name = name .. " pt." .. tostring(pageindex)
		end

		local pass = #str <= limit
		local warn = #str >= limit_warn
		
		if not pass then
			local msg = string.format("codex entry '%s' doesn't fit into %d byte limit! (%d bytes)", name, limit, #str)
			ErrorNoHalt(msg)
		elseif warn then
			jcms.printf("codex entry '%s' is getting dangerously close to the %d byte limit (%d bytes)", name, limit, #str)
		else
			--jcms.printf("%s - all good", name)
		end
	end

	local function validate(t)
		for k, v in pairs(t) do
			if v.text then
				validate_str(v.text, v.name)
			elseif v.pages then
				for i, page in ipairs(v.pages) do
					validate_str(page, v.name, i)
				end
			end
		end
	end

	pcall(validate, jcms.codex)
	pcall(validate, jcms.codex_legacy)
	pcall(validate, jcms.codex_logs)
end
-- }}}
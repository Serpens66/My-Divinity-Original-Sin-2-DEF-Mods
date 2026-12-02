-- https://github.com/Norbyte/ositools/blob/master/Docs/LuaAPIDocs.md and the changelogs for v56 onwards, because they are not included in docu

-- Version in meta.lsx:
-- Major +268.435.456
-- Minor +16.777.216
-- Revision +65536
-- Build +1
-- 1.0.0.0 -> 268.435.456
-- 1.1.0.0 -> 285.212.672
-- 1.2.0.0	-> 301.989.888	
-- 1.3.0.0	-> 318.767.104
-- 1.0.1.0 -> 268500992
-- 1.0.3.0 -> 268632064

-- dump a table: _D(table)


-- Ext.Vars.RegisterModVariable(ModuleUUID, "NPCDifficultySettings", {Server = true, Client = true, SyncToClient = true})

-- TODO:
-- über ItemCombo loopen: for i,combo in pairs(Ext.Stats.GetStats("ItemCombination")) do local recipe = Ext.Stats.ItemCombo.GetLegacy(combo)
-- und dafür sorgen, dass es immer mind. 10% günstiger ist die Zutaten einzeln zu kaufen, als das Result (sofern Zutat dabei Consume/Transform)
-- Dabei wohl so vorgehen, dass mit results angefangen wird, die selbst kein ingerdient sind, damit ich nicht die Zutatenpreise 
-- für zb kleinen heiltrank anpasse und danach den preis für die zutat kleiner heiltrank ändere


SharedFns = {}

LeaderGetsLeaderBuff = 1 -- is changed via modsettings

-- Immortal_Segeant_Redux and Gwydian
SharedFns.MakeImmortalcharGUIDs = {"ed64ea06-9060-4b29-88dd-623ab008fae6", -- S_GLO_LV_HenchmenRecruiter
  "632e47f2-22c3-4342-b3f7-152dd3534f3b", -- S_RC_OIL_InnerField_Sourcerer
  "050fbbf9-3fc9-40cd-9cbb-43b4b3754a5e", -- S_GLO_RedPrincess
}


-- Ext.Print("Shared Script Started Serp66 Mod Collection")



-- TODO:
-- gucken ob der hier antwortet wie man eingige der ungenutzten Talente ins UI bekommt um sie selbst wählen zu können:
-- https://discord.com/channels/98922182746329088/991371940201766932/1441427242852024534
-- TODO: obwohl Divine Talents code auto-aktiviert wird, sind die Talente nicht in Talentliste sichtbar... also diese dann auch sichtbar machen



-- ##########################################################
-- ##################  helpers  #############################
-- ##########################################################
-- 

-- statusses which have no stats
local engineStatuses = {
	CLEAN=true,
  CLIMBING=true,
  SOURCE_MUTED=true,
  DRAIN=true,
  POLYMORPHED=true,
  CHARMED=true,
  INFUSED=true,
  HIT=true,
  IDENTIFY=true,
  DYING=true,
  THROWN=true,
  LYING=true,
  SNEAKING=true,
  CONSUME=true,
  ROTATE=true,
  SHACKLES_OF_PAIN=true,
  UNSHEATHED=true,
  WIND_WALKER=true,
  DARK_AVENGER=true,
  AOO=true,
  SHACKLES_OF_PAIN_CASTER=true,
  SITTING=true,
  FLANKED=true,
  LINGERING_WOUNDS=true,
  CHANNELING=true,
  DAMAGE=true,
  EXPLODE=true,
  SMELLY=true,
  SPIRIT_VISION=true,
  INCAPACITATED=true,
  SPARK=true,
  UNLOCK=true,
  EFFECT=true,
  STANCE=true,
  FORCE_MOVE=true,
  SPIRIT=true,
  FLOATING=true,
  CONSTRAINED=true,
  SUMMONING=true,
  MATERIAL=true,
  LEADERSHIP=true,
  COMBUSTION=true,
  TUTORIAL_BED=true,
  TELEPORT_FALLING=true,
  INFECTIOUS_DISEASED=true,
  OVERPOWER=true,
  REMORSE=true,
  REPAIR=true,
  ENCUMBERED=true,
  UNHEALABLE=true,
  ACTIVE_DEFENSE=true,
  DECAYING_TOUCH=true,
  ADRENALINE=true,
  INSURFACE=true,
  BOOST=true,
  COMBAT=true,
  STORY_FROZEN=true,
}

-- choices = {choice1={weight=10},choice2={weight=20}} --> choice2 as double chance to be chosen.
-- the same choice can be chosen multiple times
SharedFns.weighted_random_choices = function(choices, num_choices)
  local function weighted_total(choices)
    local total = 0
    for choice, v in pairs(choices) do
      total = total + v.weight
    end
    return total
  end
  local picks = {}
  for i = 1, num_choices do
    local pick
    local threshold = Ext.Random() * weighted_total(choices)
    for choice, v in pairs(choices) do
      threshold = threshold - v.weight
      pick = choice
      if threshold <= 0 then
        break
      end
    end
    table.insert(picks, pick)
  end
  return picks
end
-- choices = {"a","b","c"}
SharedFns.random_choice = function(choices)
  return choices[Ext.Random(#choices)]
end


-- returns the first key from table with value x
SharedFns.table_contains_value = function(tbl, x)
  for k,v in pairs(tbl) do
    if v == x then 
      return k -- also 0 is considered true in lua. and false/nil wont be used as key for sure. so its fine to return k here
    end
  end
  return false
end

SharedFns.table_removearrayvalue = function(t, valueToRemove)
  for i = #t, 1, -1 do
    if t[i] == valueToRemove then
      table.remove(t, i)
    end
  end
end
SharedFns.table_removetablevalue = function(t, lookup_value, removeall)
  for k, v in pairs(t) do
    if v == lookup_value then
      t[k] = nil
      if not removeall then
        break
      end
    end
  end
end


local function deepcopy(orig, copies)
  copies = copies or {}
  local orig_type = type(orig)
  local copy
  if orig_type == 'table' then
      if copies[orig] then
          copy = copies[orig]
      else
          copy = {}
          copies[orig] = copy
          for orig_key, orig_value in next, orig, nil do
              copy[deepcopy(orig_key, copies)] = deepcopy(orig_value, copies)
          end
          setmetatable(copy, deepcopy(getmetatable(orig), copies))
      end
  else -- number, string, boolean, etc
      copy = orig
  end
  return copy
end

function SharedFns.RegisterProtectedOsirisListener(event, arity, state, callback)
	Ext.Osiris.RegisterListener(event, arity, state, function(...)
		if Ext.Server.GetGameState() == "Running" then
			local b,err = xpcall(callback, debug.traceback, ...)
			if not b then
				Ext.PrintError("ERROR: ",err)
			end
		end
	end)
end

function GetPartyMembersNearby(charGUID,distance)
  charGUID = charGUID or Osi.CharacterGetHostCharacter()
  local nearby={}
  for _,tupl in ipairs(Osi.DB_JoinedParty:Get(nil)) do -- also includes some dummies and summons and party members (story) that are not currently within your 4 active characters!
    if Osi.GetDistanceTo(charGUID,tupl[1])<=distance then -- so checking a distance <= 50 will be most useful to find close chars
      table.insert(nearby,tupl[1])
    end
  end
  return nearby
end

-- important when comparing charGUID or using as key. all game/extender functions can handel both
local function UnifycharGuid(charGUID)
  local char = Ext.Entity.GetCharacter(charGUID)
  return char and char.MyGuid or charGUID,char -- looks slightly different..: Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd vs c451954c-73bf-46ce-a1d1-caa9bbdc3cfd
end

---Returns the currently-controlled character on the client.  
---@param playerIndex integer? Defaults to 1.
---@return EclCharacter
local function Client_GetCharacter(playerIndex)
  playerIndex = playerIndex or 1
  local playerManager = Ext.Entity.GetPlayerManager()
  local char = Ext.Entity.GetCharacter(playerManager.ClientPlayerData[playerIndex].CharacterNetId) ---@type EclCharacter
  return char
end

local SkillbookTemplates = Mods and Mods.EpipEncounters and Mods.EpipEncounters.Epip and Mods.EpipEncounters.Epip.GetFeature("SkillbookTemplates")
SharedFns.GetSkillbooksForSkill = function(skill)
  local skillbooks = {} -- most of the time 1 but could be more than 1
  if SkillbookTemplates then -- requires Epip installed
    local skillbook_templates = SkillbookTemplates and SkillbookTemplates.GetForSkill(skill) or nil
    for _,template in ipairs(skillbook_templates) do
      local root = Ext.Template.GetTemplate(template)
      if root and root.Stats and not SharedFns.table_contains_value(skillbooks,root.Stats) then
        table.insert(skillbooks,root.Stats)
      end
    end
  end
  return skillbooks
end


-- ##################################################################
-- ##################################################################
-- ##################################################################


-- eg. heal enemies when starting combat when they are below 55% health because of mods changing their HP
SharedFns.DoHeal = function(charGUID,healPlayer,healOthers,ifbelowhealthpercent,healtopercent,char)
  ifbelowhealthpercent = ifbelowhealthpercent or 100
  healtopercent = healtopercent or 100
  char = char or Ext.Entity.GetCharacter(charGUID)
  if char~=nil and not char.Dead and Osi.CharacterGetHitpointsPercentage(charGUID)<ifbelowhealthpercent and ((healPlayer and char.IsPlayer) or (healOthers and not char.IsPlayer)) then 
    Osi.CharacterSetHitpointsPercentage(charGUID,healtopercent) -- (CHARACTERGUID)_Character, (INTEGER)_Percentage
  end
end

-- lua can fetch and add/delete information from database (DB), but can not create new entries.
-- So one still needs an osiris script to init new DB tables (eg. DB_CheckedPawn from MobilityRedux)
-- Alternativ Tags (Osiris) nutzen, aber diese sind langsam, also nur selten nutzen
-- SetTag 	(GUIDSTRING)_Source, (STRING)_Tag
-- IsTagged 	[in](GUIDSTRING)_Target, [in](STRING)_Tag, [out](INTEGER)_Bool
-- ClearTag 	(GUIDSTRING)_Source, (STRING)_Tag
SharedFns.AddTalent = function(charGUID,Talent,compensateTalentPoint,Tag,char)
  local BuggedTalents = {"Throwing", "WandCharge","BeastMaster","PainDrinker","DeathfogResistant","Sourcerer","Rag"} -- talents which dont work properly with CharacterAddTalent (noticeable that they have no effect, not displayed and also not removeable). But as Boost they seem to work (at least tested with BeastMaster): only the first 3 are added at all, while most likely only BeastMaster works.
  if Talent and Talent~="None" then
    char = char or Ext.Entity.GetCharacter(charGUID)
    Ext.Print("Trying add Talent "..tostring(Talent).." to "..tostring(charGUID))
    if not Tag or Osi.IsTagged(charGUID,Tag)==0 then
      if (char and not char.Stats["TALENT_"..Talent]) or (not char and Osi.CharacterHasTalent(charGUID, Talent) == 0) then
        if not SharedFns.IsPlayerMainChar(charGUID) or SharedFns.table_contains_value(BuggedTalents,Talent) then -- NPC
          Osi.NRD_CharacterSetPermanentBoostTalent(charGUID,Talent,1)--(CHARACTERGUID)_Character, (STRING)_Talent, (INTEGER)_HasTalent (_HasTalent=0 heißt entfernen und =1 heißt zufügen) -- der char TALENT_ check kann dies auch finden, der CharacterHasTalent nicht
          Osi.CharacterAddAttribute(charGUID, "Dummy", 0) -- to sync to clients
        elseif char.PlayerCustomData then -- summons also have PlayerCustomData and CharacterAddTalent works for them, BUT is not savegame persistent. So better use NRD_CharacterSetPermanentBoostTalent for everyone who is not mainchar, this is persistent
          Osi.CharacterAddTalent(charGUID, Talent)
        end
        Ext.Print("Talent "..tostring(Talent).." was added to "..tostring(charGUID))
      elseif compensateTalentPoint then
        Osi.CharacterAddTalentPoint(charGUID, 1)
        Ext.Print(tostring(charGUID).." already had Talent "..tostring(Talent)..". Got Talentpoints instead")
      end
      if Tag then
        Osi.SetTag(charGUID,Tag)
      end
    end
  end
end

-- MyStat is the return of eg. Ext.Stat.GetRaw("_Hero")
SharedFns.HasAnyAbility = function(char,abilities,MyStat)
  if MyStat then
    for _,ability in ipairs(abilities) do
      if MyStat[ability]>0 then
        return true
      end
    end
  elseif char then
    for _,ability in ipairs(abilities) do
      if char.Stats[ability]>0 then
        return true
      end
    end
  end
  return false
end

-- only character main chars (current Party) (not sure yet if controllable has any effect or if currently in party)
-- returned nicht dasselbe wie Osi.CharacterIsPlayer (denn das nimmt zb auch incarnation mit auf)
SharedFns.GetAllPlayerChars = function()
  local _players = Osi.DB_IsPlayer:Get(nil) -- Will return a list of tuples of all player characters
  local players = {}
  for _,tupl in ipairs(_players) do
    local _charGUID = tupl[1]
    local charGUID,char = UnifycharGuid(_charGUID)
    table.insert(players,charGUID)
  end
  return players
end
SharedFns.GetAnyPlayerControlled = function()
  -- return Osi.DB_IsPlayer:Get(nil)[1][1]
  return Osi.CharacterGetHostCharacter() -- ist aktuell angewählter char, bzw. wenn kein MainChar, dann erstellten char
end

SharedFns.IsPlayerEnemy = function(charGUID,playercharGUID)
  if charGUID then
    playercharGUID = playercharGUID or SharedFns.GetAnyPlayerControlled()
    if Osi.CharacterIsEnemy(playercharGUID,charGUID)==1 then -- [in](CHARACTERGUID)_Character, [in](CHARACTERGUID)_OtherCharacter, [out](INTEGER)_Bool 
      return true
    else
      return false
    end
  end
  return nil
end
-- you are also ally to yourself, so fine if both GUID are the same
SharedFns.IsPlayerAlly = function(charGUID,playercharGUID)
  if charGUID then
    playercharGUID = playercharGUID or SharedFns.GetAnyPlayerControlled()
    if Osi.CharacterIsAlly(playercharGUID,charGUID)==1 then -- [in](CHARACTERGUID)_Character, [in](CHARACTERGUID)_OtherCharacter, [out](INTEGER)_Bool 
      return true
    else
      return false
    end
  end
  return nil
end
-- IsPlayer and CharacterIsPlayer return true for the incarnation summon
-- Don't know yet how player character which are temporary controlled by AI (eg. via mods) will evaluate with this?
-- And TODO: aktuell kein Weg um bei Totem rauszufinden obs ein eigenes oder ein ally ist
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_2f9631e5-0a10-4376-87cc-dffef203f44e").Summon) -- false...
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_2f9631e5-0a10-4376-87cc-dffef203f44e").IsPet) -- false...
-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").HasOwner) -- false
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_2f9631e5-0a10-4376-87cc-dffef203f44e").HasOwner) -- true
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Ward_Wood_64018dfd-fd90-4004-bb6e-9ea3de017c50").HasOwner) -- true
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_2f9631e5-0a10-4376-87cc-dffef203f44e").InParty) -- true
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Ward_Wood_64018dfd-fd90-4004-bb6e-9ea3de017c50").InParty) -- false
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_2f9631e5-0a10-4376-87cc-dffef203f44e").IsPlayer) -- true
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Ward_Wood_64018dfd-fd90-4004-bb6e-9ea3de017c50").IsPlayer) -- false
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Ward_Wood_64018dfd-fd90-4004-bb6e-9ea3de017c50").PartyFollower) -- false
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_c9eac4b1-9391-4f12-b871-49db5c50239f").PartyFollower) -- false
-- char.CharacterControl returned im Kampf true für den, der gerade dran ist.
-- return char.IsPlayer and char.InParty and not char.HasOwner and not char.Summon and not char.PartyFollower and not char.Totem and not char.IsPet
SharedFns.IsPlayerMainChar = function(charGUID)
  local players = SharedFns.GetAllPlayerChars()
  return SharedFns.table_contains_value(players,charGUID)
end
-- Main char or summon/totem/Follower from char
-- not possible to differentiate between own and allied totem
-- SharedFns.IsCharFromPlayer = function(charGUID,char)
  -- char = char or Ext.Entity.GetCharacter(charGUID)
  -- if SharedFns.IsPlayerAlly(charGUID) then
    -- return SharedFns.IsPlayerMainChar(charGUID) -- or .. nur weil allied und Totem, ists ja nicht das eigene...
  -- end
  -- return false
-- end
-- TODO: keine ahnung ob sicher so... Totem gilt dadurch wohl auch als NPC
SharedFns.IsNPCChar = function(charGUID,char)
  char = char or Ext.Entity.GetCharacter(charGUID)
  return not char.PlayerCustomData and not char.IsPlayer
end

SharedFns.IsAnySummonSkill = function(skill,MyStat)
  if MyStat.SkillType=="Summon" then
    return true
  end
  if MyStat.SpawnObject~="" and MyStat.SpawnLifetime>0 and MyStat.ProjectileType~="Grenade" then
    return true
  end
  local SkillProperties = MyStat.SkillProperties
  if SkillProperties and type(SkillProperties)=="table" then
    for _,entry in pairs(SkillProperties) do
      if entry.Type=="Summon" then
        return true
      end
    end
  end
  return false
end
-- for _,entry in pairs(Ext.Stats.Get("Target_BloatedCorpse").SkillProperties) do for k,v in pairs(entry) do print(k,v) end end


SharedFns.GetExtType = function(obj)
  local objType
  if type(obj) == "userdata" then
    objType = getmetatable(obj)
  end
  return objType
end

-- ##################################################################
-- ###################   Events   ###################################
-- ##################################################################

-- Random CRASH (extender v60) and may break sills: Do NOT call Ext.Stats.Sync while looping over Ext.Stats.GetStats("SkillData") (or most likely an other Ext.Stats.GetStats(...)). Instead save the names of the entries you changed while looping and then do a seperate loop after the GetStats loop to call Sync for these
-- Solution: Sync is not needed within StatsLoaded
SharedFns.OnStatsLoaded = function(e)
  Ext.Print("OnStatsLoadedSerpSmallChanges_Serp Start")
      
  -- (changing _Hero directly does not work, because it is used for inheritance, which is already done on statsloaded)
  -- Half movement for Player characters (affects all player controlled units, so also summons)
  -- Movement Wert für StoryPlayer usw kommt anscheinend on top auf _Base, ist also ein Bonus für die Schwierigkeit. also einfach alle werte halbieren (vanilla sind die Player werte 0)

  
  -- DivineTalentsGiftpackMod (do a bit more than in BalancedIndomitableForAll Mod)
  local Stats_Indomitable = Ext.Stats.GetRaw("Stats_Indomitable")-- only exists if giftbag is enabled
  if Stats_Indomitable then
    local Stats_Indomitable_Flags = Stats_Indomitable["Flags"]
    if Stats_Indomitable_Flags then
      for _,flag in ipairs({"ChickenImmunity","CrippledImmunity","FearImmunity","FreezeImmunity","KnockdownImmunity","PetrifiedImmunity","StunImmunity","MadnessImmunity","CharmImmunity"}) do
        if not SharedFns.table_contains_value(Stats_Indomitable_Flags,flag) then
          table.insert(Stats_Indomitable_Flags,flag)
        end
      end
      Ext.Stats.GetRaw("Stats_Indomitable")["Flags"] = Stats_Indomitable_Flags
    end
    Ext.Stats.GetRaw("MADNESS")["ImmuneFlag"] = "MadnessImmunity" 
  end
  
  -- ImprovedDoorOfEternity
  Ext.Stats.GetRaw("Shout_CloseTheDoor")["ActionPoints"] = 2
  local MyStat = Ext.Stats.Get("Shout_CloseTheDoor")
  MyStat["TargetConditions"] = "Ally&Summon&!Spirit" -- MySummon&!Spirit -- GetRaw does not work for TargetConditions
  local SkillProperties = MyStat["SkillProperties"] -- in Stat ists eine table, daher einfacher strukturiert, als die userdata in GetRaw
  if SkillProperties and type(SkillProperties)=="table" then
    for _,entry in pairs(SkillProperties) do
      if entry.Action=="ETERNITY_DOOR" then
        entry.Duration = 5*6 -- from 3 to 5 rounds
        break
      end
    end
    Ext.Stats.Get("Shout_CloseTheDoor")["SkillProperties"] = SkillProperties
  end
  
  -- infinite Shout_SpiritVision
  local SkillProperties = Ext.Stats.Get("Shout_SpiritVision")["SkillProperties"]
  if SkillProperties and type(SkillProperties)=="table" then
    for _,entry in pairs(SkillProperties) do
      if entry.Action=="SPIRIT_VISION" then
        entry.Duration = -1
        break
      end
    end
    Ext.Stats.Get("Shout_SpiritVision")["SkillProperties"] = SkillProperties
  end
  
  -- ViableGateway
  Ext.Stats.GetRaw("UNI_PlanarGateway")["UseAPCost"] = 1
  local MyStat = Ext.Stats.GetRaw("Summon_PlanarGateway")
  MyStat["ActionPoints"] = 3
  MyStat["Cooldown"] = 10
  MyStat["Lifetime"] = 4
  MyStat["Memory Cost"] = 1
  MyStat["Magic Cost"] = 0
  MyStat["TeleportsUseCount"] = 10
  MyStat["Tier"] = "Novice"
  
  -- infinite InnateBlessBalanced
  local MyStat = Ext.Stats.GetRaw("Target_Bless")
  MyStat["ActionPoints"] = 2
  MyStat["Cooldown"] = 5
  MyStat["Memory Cost"] = 0
  MyStat["Magic Cost"] = 0
  local MyStat = Ext.Stats.GetRaw("Target_Curse")
  MyStat["ActionPoints"] = 2
  MyStat["Cooldown"] = 5
  MyStat["Memory Cost"] = 0
  MyStat["Magic Cost"] = 0
  
  -- Make Hasted and Slowed increase/decrease Initiative by 5
  local MyStat = Ext.Stats.GetRaw("Stats_Hasted")
  MyStat["Initiative"] = 5
  local MyStat = Ext.Stats.GetRaw("Stats_Slowed")
  MyStat["Initiative"] = -5
  
  -- nerf Summoning Harmony spell by halfing the heal and magic armor it provides (again because you have much more summons now), but also add physical armor to it.
  local MyStat = Ext.Stats.GetRaw("HARMONY")
  MyStat["HealValue"] = 25
  local MyStat = Ext.Stats.GetRaw("HARMONY_MA")
  MyStat["HealValue"] = 10
  local MyStat = Ext.Stats.GetRaw("HARMONY_PA_SERP")
  MyStat["HealValue"] = 10
  local MyStat = Ext.Stats.Get("Target_Harmony") -- add HARMONY_PA_SERP to Target_Harmony SkillProperties
  local SkillProperties = MyStat["SkillProperties"] -- in stat ists eine table, daher einfacher strukturiert, als die userdata in GetRaw
  if SkillProperties and type(SkillProperties)=="table" then
    local copyentry = nil
    for _,entry in pairs(SkillProperties) do
      if entry.Action=="HARMONY_MA" then
        copyentry = entry -- just to have a sample
        break
      end
    end
    if copyentry then
      local newentry = deepcopy(copyentry)
      newentry.Action = "HARMONY_PA_SERP"
      table.insert(SkillProperties,newentry)
      MyStat["SkillProperties"] = SkillProperties
    end
  end
  
  
  -- Sneak 2AP
  Ext.ExtraData["SneakDefaultAPCost"] = 2
  
  -- from 4 to 20
  Ext.ExtraData["MaximumSummonsInCombat"] = 20
  
  -- nerf the bonus hp/attack your summons get from summoning ability from 10% per point to 5% per point, because with more summons, it is too OP otherwise
  Ext.ExtraData["SummoningAbilityBonus"] = 5 -- vanilla 10, overwritten by modsetting SummonsBuffPerPoint
  local MyStat = Ext.Stats.GetRaw("Stats_Summoning_Ability")
  MyStat["VitalityBoost"] = 5
  MyStat["DamageBoost"] = 5
  MyStat["ArmorBoost"] = 5
  MyStat["MagicArmorBoost"] = 5
  
  local MyStat = Ext.Stats.GetRaw("Shout_BanishSelf")
  MyStat["Icon"] = "Skill_Source_BanishSummon"
  
  
  -- MiniMemoryBuff from 3 to 5
  Ext.ExtraData["CharacterBaseMemoryCapacity"] = 5
  
  -- less powerful lifesteal through necromacy from 10 to 7
  Ext.ExtraData["SkillAbilityLifeStealPerPoint"] = 7
  
  -- from 8. 
  Ext.ExtraData["LeadershipRange"] = 12
  
  local CopyLeaderShipStats = {"APCostBoost","APMaximum","APRecovery","APStart","AccuracyBoost","AirResistance","AirResistancePenetration","AirSpecialist","Armor","ArmorBoost","Barter","ChanceToHitBoost","Constitution","CorrosiveResistancePenetration","CriticalChance","DamageMultiplier","DamageRange","DamageBoost","DodgeBoost","DualWielding","EarthResistance","EarthResistancePenetration","EarthSpecialist","Finesse","Strength","FireResistance","FireResistancePenetration","FireSpecialist","Initiative","Leadership","LifeSteal","Loremaster","Luck","MagicArmor","MagicArmorBoost","MagicPoints","MagicResistancePenetration","MaxSummons","Movement","MovementSpeedBoost","Necromancy","PainReflection","Perseverance","Persuasion","PhysicalResistance","PhysicalResistancePenetration","PiercingResistance","PiercingResistancePenetration","PoisonResistance","PoisonResistancePenetration","Polymorph","RangeBoost","Ranged","RangerLore","RogueLore","SPCostBoost","ShadowResistancePenetration","Sight","SingleHanded","Sneaking","Sourcery","SummonLifelinkModifier","Summoning","Telekinesis","Thievery","TwoHanded","Vitality","VitalityBoost","VitalityPercentage","WarriorLore","WaterResistance","WaterResistancePenetration","WaterSpecialist",}
  
  local vanillaleaderstat = Ext.Stats.Get("SKILLBOOST_Leadership")
  local LeadershipAllResBonus = Ext.ExtraData["LeadershipAllResBonus"] or 0 -- for whatever reason ExtraData["LeadershipAllResBonus"] has no effect ? make it have an effect on vanilla and my mod
  local LeadershipDodgingBonus = Ext.ExtraData["LeadershipDodgingBonus"] or 0
  if LeadershipDodgingBonus~=2 then
    vanillaleaderstat.DodgeBoost = LeadershipDodgingBonus
  end
  if LeadershipAllResBonus~=3 then
    vanillaleaderstat.FireResistance = LeadershipAllResBonus
    vanillaleaderstat.EarthResistance = LeadershipAllResBonus
    vanillaleaderstat.WaterResistance = LeadershipAllResBonus
    vanillaleaderstat.AirResistance = LeadershipAllResBonus
    vanillaleaderstat.PoisonResistance = LeadershipAllResBonus
  end
  
  local myleaderstat = Ext.Stats.Get("Stats_LeadershipSerp") -- copy vanilla leadership stat values into my leadership (have to use another stat, because StackId causes problems otherwise)
  for _,statname in ipairs(CopyLeaderShipStats) do
    myleaderstat[statname] = vanillaleaderstat[statname]
  end



  -- Taunt_Range_Increased
  Ext.Stats.GetRaw("Shout_Taunt")["AreaRadius"] = 8
  Ext.Stats.GetRaw("Shout_WolfTaunt")["AreaRadius"] = 8
  Ext.Stats.GetRaw("Shout_EnemyTaunt")["AreaRadius"] = 8
  Ext.Stats.GetRaw("Shout_IncarnateTaunt")["AreaRadius"] = 8
  
  -- improve supercharge, because it only increases basedamage, which is like 20% in total, because most damage comes from boni for summons...
  -- therefore also make it always Critical hit, to increase total damage even more (found no way to flat multiply total damage)
  Ext.Stats.Get("Stats_Supercharge")["CriticalChance"]=100
  
  -- Controls are Back! StunnableMobs: reduce armor, but higher HP to not punish too much for doing differnent damage types
  -- need ModVars to persistent save these values, to allow modsettings to change them and use new values on reloading the save
  -- because LeaderLib Modsettings do load long after StatsLoaded, while changes after StatsLoaded in difficulty settings have no effect anymore
  -- local ModVars = Ext.Vars.GetModVariables(ModuleUUID)
  -- Ext.Print("MODWARS: ",ModVars.NPCDifficultySettings)
  -- local NPCDifficultySettings = ModVars.NPCDifficultySettings or {
  
  
  local NPCDifficultySettings = {}
  if Mods.LeaderLib then -- Modsettings from LeaderLib are not yet loaded in StatsLoaded, but only here changing the Difficulties has any effect. So we read them out from settings file
    local json = Ext.IO.LoadFile("LeaderLib_GlobalSettings.json", "user")
    if json then
      local data = Ext.Json.Parse(json).Mods[ModuleUUID]
      if data then
        for var,value in pairs(data.Global.Variables) do
          if var:find("NPCDiff",1,true) then
            -- Ext.Print("SmallChanges_Serp",var,value.Value)
            NPCDifficultySettings[var] = value.Value
          end
        end
      end
    end
  end
  NPCDifficultySettings = next(NPCDifficultySettings) and NPCDifficultySettings or {
    CasualArmorNPCDiff=-50,
    CasualMagicArmorNPCDiff=-50,
    CasualVitalityNPCDiff=-15,
    CasualMovementNPCDiff=0,
    CasualDamageNPCDiff=-30,
    NormalArmorNPCDiff=-25,
    NormalMagicArmorNPCDiff=-25,
    NormalVitalityNPCDiff=33,
    NormalMovementNPCDiff=10,
    NormalDamageNPCDiff=0,
    HardcoreArmorNPCDiff=0,
    HardcoreMagicArmorNPCDiff=0,
    HardcoreVitalityNPCDiff=100,
    HardcoreMovementNPCDiff=25,
    HardcoreDamageNPCDiff=50,
  }
  local MyStat = Ext.Stats.Get("CasualNPC")
  MyStat["ArmorBoost"] = NPCDifficultySettings.CasualArmorNPCDiff
  MyStat["MagicArmorBoost"] = NPCDifficultySettings.CasualMagicArmorNPCDiff
  MyStat["Vitality"] = NPCDifficultySettings.CasualVitalityNPCDiff
  MyStat["MovementSpeedBoost"] = NPCDifficultySettings.CasualMovementNPCDiff
  MyStat["DamageBoost"] = NPCDifficultySettings.CasualDamageNPCDiff
  local MyStat = Ext.Stats.Get("NormalNPC")
  MyStat["ArmorBoost"] = NPCDifficultySettings.NormalArmorNPCDiff
  MyStat["MagicArmorBoost"] = NPCDifficultySettings.NormalMagicArmorNPCDiff
  MyStat["Vitality"] = NPCDifficultySettings.NormalVitalityNPCDiff
  MyStat["MovementSpeedBoost"] = NPCDifficultySettings.NormalMovementNPCDiff
  MyStat["DamageBoost"] = NPCDifficultySettings.NormalDamageNPCDiff
  local MyStat = Ext.Stats.Get("HardcoreNPC")
  MyStat["ArmorBoost"] = NPCDifficultySettings.HardcoreArmorNPCDiff
  MyStat["MagicArmorBoost"] = NPCDifficultySettings.HardcoreMagicArmorNPCDiff
  MyStat["Vitality"] = NPCDifficultySettings.HardcoreVitalityNPCDiff
  MyStat["MovementSpeedBoost"] = NPCDifficultySettings.HardcoreMovementNPCDiff
  MyStat["DamageBoost"] = NPCDifficultySettings.HardcoreDamageNPCDiff
  
  -- based on idea: Make Grenades Great again GrenadesImproved, nur die grenade buffs, nicht die 2 neuen grenades
  -- not 1:1 the same changes, but on rough rules to automate it
  -- local grenades = {"Projectile_Grenade_Nailbomb","Projectile_Grenade_Molotov","Projectile_Grenade_CursedMolotov","Projectile_Grenade_ChemicalWarfare","Projectile_Grenade_Ice","Projectile_Grenade_BlessedIce","Projectile_Grenade_Holy","Projectile_Grenade_Taser","Projectile_Grenade_Tremor","Projectile_Grenade_SmokeBomb","Projectile_Grenade_WaterBlessedBalloon","Projectile_Grenade_PoisonFlask","Projectile_Grenade_CursedPoisonFlask","Projectile_Grenade_Love","Projectile_Grenade_ArmorPiercing","ProjectileStrike_Grenade_ClusterBomb","ProjectileStrike_Grenade_CursedClusterBomb"}
  -- for _,grenade in ipairs(grenades) do
  local reduceAPforGrenadeObjects = {}
  for i,skill in pairs(Ext.Stats.GetStats("SkillData")) do
    local MyRawStat = Ext.Stats.GetRaw(skill)
    local MyStat = Ext.Stats.Get(skill)
    if MyRawStat.ProjectileType=="Grenade" then
      MyRawStat.Ability = "Ranger" -- make it scale with finesse
      local DamageMultiplier = MyStat["Damage Multiplier"]
      local DamageRange = MyStat["Damage Range"]
      if DamageMultiplier and DamageMultiplier>0 then
        MyRawStat["Damage Multiplier"] = DamageMultiplier and DamageMultiplier * 0.8 or 0 -- since scale with finesse
        MyRawStat["Damage Range"] = DamageRange and DamageRange * 3 or 0
      else -- reduce AP costs for the ones which do no damage, must be done in the grenade object, not the skill...
        table.insert(reduceAPforGrenadeObjects,MyStat.MovingObject)
      end
    -- make every summoning skill require at least Summoning 1
    elseif SharedFns.IsAnySummonSkill(skill,MyStat) and not skill:find("Enemy",1,true) then
      local Requirements = MyStat.MemorizationRequirements
      local summonreq = false
      local anyreq = nil
      for i,Requirement in ipairs(Requirements) do
        anyreq = Requirement
        if Requirement.Requirement=="Summoning" then
          summonreq = true
        end
      end
      if not summonreq and anyreq then
        local newreq = deepcopy(anyreq)
        newreq.Requirement = "Summoning"
        newreq.Param = 1
        table.insert(Requirements,newreq)
      end
      MyStat.MemorizationRequirements = Requirements
      local skillbooks = SharedFns.GetSkillbooksForSkill(skill)
      for _,skillbook in ipairs(skillbooks) do
        local skillbookstat = Ext.Stats.Get(skillbook) -- not using Raw, so it is a table we can easily add stuff to
        if skillbookstat then
          local reqabilitiesbook = skillbookstat.Requirements
          local anyreq = nil
          local summonreq = false
          for i,Requirement in ipairs(reqabilitiesbook) do
            anyreq = Requirement
            if Requirement.Requirement=="Summoning" then
              summonreq = true
            end
          end
          if not summonreq and anyreq then
            local newreq = deepcopy(anyreq)
            newreq.Requirement = "Summoning"
            newreq.Param = 1
            table.insert(reqabilitiesbook,newreq)
          end
          skillbookstat.Requirements = reqabilitiesbook
        end
      end
    end
  end
  -- reduce weight of grenades
  for i,obj in pairs(Ext.Stats.GetStats("Object")) do
    if obj:find("Grenade",1,true) then
      local MyStat = Ext.Stats.GetRaw(obj)
      MyStat.Weight = MyStat.Weight / 2 -- half weight
      if SharedFns.table_contains_value(reduceAPforGrenadeObjects,MyStat.RootTemplate) then
        MyStat.UseAPCost = MyStat.UseAPCost-1
      end
    -- change MinLevel of skillbooks (also have a setting to change it again, not sure though if merchants automatically adjust to this?)
    elseif obj:lower():find("skillbook",1,true) then
      local stat = Ext.Stats.Get(obj)
      if stat and stat.MinLevel==4 then
        stat.MinLevel = 5
      end

    end
  end
  
  -- SkillsScaleWithWeaponStat -- also means with a lvl 1 weapon you also do at lvl 20 nearly no damage with spells..
   -- and with strong weapon spells do much more damage than without weapon scaling..
  -- for i,skill in pairs(Ext.Stats.GetStats("SkillData")) do
    -- Ext.Stats.GetRaw(skill).UseWeaponDamage = "Yes"
    -- Ext.Stats.GetRaw(skill).UseCharacterStats = "Yes"
    ------------ Ext.Stats.GetRaw(skill).UseWeaponProperties = "Yes"
  -- end
  
  local ReduceLoremaster = true
  if Mods.LeaderLib then -- Modsettings from LeaderLib are not yet loaded in StatsLoaded
    local json = Ext.IO.LoadFile("LeaderLib_GlobalSettings.json", "user")
    if json then
      local data = Ext.Json.Parse(json).Mods[ModuleUUID]
      if data and data.Global.Variables.NPCLoremasterReduction then
        ReduceLoremaster = data.Global.Variables.NPCLoremasterReduction.Value==1
      end
    end
  end
  if ReduceLoremaster then
    -- NoPsychicEnemies (reduce Loremaster for enemies)
    for i,char in pairs(Ext.Stats.GetStats("Character")) do
      local MyStat = Ext.Stats.GetRaw(char)
      local Loremaster = MyStat.Loremaster
      if Loremaster and Loremaster>0 then
        local Repair = MyStat.Repair
        if not Repair or Repair==0 then -- the ones who can Repair are usually merchants which should be able to identify your items, so not change Loremaster for them
          MyStat.Loremaster = math.max(Loremaster-2,0)
        end
      end
    end
  end
  
  -- Make Spears scale with Strength instead Finesse (done in Sver file in modsettings)
  
  
  
  -- make giftbag containers dropable
  -- coutcommented, because they really loose their function this way ?!
   -- workaround: Epip multi select: this way can be moved to other char and also marked as Ware. and Ware can be sold
  -- local giftbagtemplates = {"7fee91ba-fa82-4928-8bab-886a0d84ad0e","f5874b2d-ee95-45af-bd87-f37fc6803ef8","39715850-1093-423c-b116-91d5df2df8e5","b5fa4223-7951-4800-a943-4f9f40147615","099c3bb5-c32a-4b83-9d45-dae44387ce5f","b17d8d2a-14cc-48b0-b477-5e53d7abd2eb","2060995e-255e-48cb-b292-095eb871e2fc","47838f1d-479b-4c5d-84f2-fee6eff4dc38","d23d4797-6d6c-4793-b5c3-e6ed000a64b7","5675f53c-b2d7-4ce7-b6b4-967f62573937","612bc443-f654-4116-9419-d298ae2f9bcf","cdef1bc4-df4e-4d51-af18-f0094cab6e43","7a200322-3802-4f62-b3ff-48cd426be43a","40553018-7036-4bb6-9905-7058dcaf0a41","30a59c9f-873f-4137-a2ea-6154e12645aa","93b6ae3d-5733-4a38-bb48-80e913f2f21c","001c7951-f98b-4739-adae-1a66ca9bf838","1278faf7-5a91-499b-a2c6-6c1922243690","490e500a-ba71-45b2-a602-cf46e71e42ac","e676d5f0-8aa2-4a1e-934b-48626bfb9773","c7804224-080e-46d0-bab4-03fbfd0f9e8e","69d2ec50-1e00-44d6-8dad-8c360c122060","d9da5d77-6833-4338-ad70-a2a2e28e550e"}
  -- for _,templateid in ipairs(giftbagtemplates) do
    -- local template = Ext.Template.GetTemplate(templateid)
    -- if template then
      -- template.IsPinnedContainer = false
    -- end
  -- end
  
  -- make food last longer (vanilla 3 turns)
  for i,obj in pairs(Ext.Stats.GetStats("Potion")) do
    local MyStat = Ext.Stats.Get(obj)
    if MyStat then
      if obj=="CON_Drink_Cup_A_Water" or obj=="CON_Drink_Glass_A_Wine" or obj=="CON_Drink_Mug_A_Tea" then
        MyStat.ObjectCategory="Drink" -- bugfix
      end
      if MyStat.ObjectCategory=="Food" or MyStat.ObjectCategory=="Drink" or MyStat.ObjectCategory=="Fish" then
        MyStat.Duration = MyStat.Duration * 3
      end
    end
  end
  
  -- reduce source costs for infusion skills
  local SkillsToReduceMP = {"Target_NecrofireInfusion","Target_AcidInfusion","Target_CursedElectricInfusion","Target_CursedBloodInfusion",
    "Target_CursedOilInfusion","Target_IceInfusion","Target_BlessedSmokeCloud"}
  for i,name in pairs(Ext.Stats.GetStats("SkillData")) do
    local stat = Ext.Stats.Get(name)
    if stat then
      if SharedFns.table_contains_value(SkillsToReduceMP,name) or SharedFns.table_contains_value(SkillsToReduceMP,stat.Using) then -- also hitting inheritance by checking Using (nil if not used)
        if stat["Magic Cost"]>1 then
          stat["Magic Cost"] = 1
        end
      end
    end
  end
  local stat = Ext.Stats.Get("Target_Fatality")
  if stat then
    stat["Magic Cost"] = 2
  end
  
  
  Ext.Print("OnStatsLoadedSerpSmallChanges_Serp Ende")
  
end

-- give the Leader also the Leadership status buff
-- done by giving every Leader the status LEADERSHIP_SERP. And if both LEADERSHIP_SERP and LEADERSHIP is active,
 -- deactivate the lesser one by changing StatsMultiplier=0
function AdjustLeaderLeadership(charGUID,Leadershiplevel)
  if LeaderGetsLeaderBuff then
    local Leadershiplevel = Leadershiplevel or Osi.CharacterGetAbility(charGUID,"Leadership")
    if Leadershiplevel and Leadershiplevel>0 then
      if Osi.HasActiveStatus(charGUID,"LEADERSHIP_SERP")==0 then
        Osi.ApplyStatus(charGUID,"LEADERSHIP_SERP",-1,1,charGUID)
      end
      local char = Ext.Entity.GetCharacter(charGUID)
      if char then
        local LEADERSHIP_SERP = char:GetStatus("LEADERSHIP_SERP")
        local LEADERSHIP = char:GetStatus("LEADERSHIP") -- we could also loop over all stati with char.StatusMachine.Statuses
        local Leadershipstatuslevel = LEADERSHIP and LEADERSHIP.StatsMultiplier or 0
        if Leadershiplevel >= Leadershipstatuslevel then
          LEADERSHIP_SERP.StatsMultiplier = Leadershiplevel
          if LEADERSHIP then
            LEADERSHIP.StatsMultiplier = 0
          end
        else
          LEADERSHIP_SERP.StatsMultiplier = 0
          if LEADERSHIP then
            LEADERSHIP.StatsMultiplier = LEADERSHIP.Strength
          end
        end
      end
    elseif Osi.HasActiveStatus(charGUID,"LEADERSHIP_SERP")==1 then
      Osi.RemoveStatus(charGUID,"LEADERSHIP_SERP")
    end    
  end
end


-- Give BeastMaster talent to ever player with Summoning>=3
-- ok, the talent is too buggy to apply/remove, even when using NRD_CharacterSetPermanentBoostTalent instead.
-- so not using it, instead using the solution from LaughinLeader in SummoningTweaks to increase the max summon limit
 -- this way we can increase it even further, like 2 summons at summoning 3, 3 summons at 6 and 4 summons at 9.
SharedFns.ChangeBeastMaster = function(_charGUID)
  local charGUID,char = UnifycharGuid(_charGUID)
  if SharedFns.IsPlayerMainChar(charGUID) then
    summoninglevel = Osi.CharacterGetAbility(charGUID,"Summoning")
    if summoninglevel then
      Ext.Print("SmallChanges_Serp, ChangeBeastMaster: ",_charGUID,summoninglevel)
      -- in theory it is enough to just add the same status x times (if we dont use StackId in the status stats), but RemoveStatus can only remove all or nothing, so to better allow removing one extra summon, we use 3 different stati
      if summoninglevel<3 then
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_1")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_2")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_3")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_4")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_5")
      elseif summoninglevel>=3 and summoninglevel<6 then
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_1",-1,1)
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_2")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_3")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_4")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_5")
      elseif summoninglevel>=6 and summoninglevel<9 then
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_1",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_2",-1,1)
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_3")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_4")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_5")
      elseif summoninglevel>=9 and summoninglevel<12 then
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_1",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_2",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_3",-1,1)
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_4")
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_5")
      elseif summoninglevel>=12 and summoninglevel<15 then
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_1",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_2",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_3",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_4",-1,1)
        Osi.RemoveStatus(charGUID,"MAX_SUMMONS_INC_SERP_5")
      elseif summoninglevel>=15 then
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_1",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_2",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_3",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_4",-1,1)
        Osi.ApplyStatus(charGUID,"MAX_SUMMONS_INC_SERP_5",-1,1)
      end
    else
      Ext.Print("SmallChanges_Serp: ChangeBeastMaster: summoninglevel is nil?! for char",charGUID,summoninglevel,Osi.CharacterGetAbility(charGUID,"Summoning"))
    end
  end
end

-- #############
-- Server


SharedFns.OnSaveLoaded = function(major, minor, patch, build)
  local players = SharedFns.GetAllPlayerChars()
  for _,charGUID in ipairs(players) do

    -- Ext.Print("SmallChanges_Serp: OnSaveLoaded",charGUID)
    local modsettings = Mods and Mods.LeaderLib and Mods.LeaderLib.SettingsManager and Mods.LeaderLib.SettingsManager.GetMod(ModuleUUID)
    if modsettings then
      if modsettings.Global:GetVariable("AddFreeEquipTalent", 1)==1 then
        SharedFns.AddTalent(charGUID,"InventoryAccess",false,"InventoryAccess_Serp") -- cheaper changing equipment during fight
      else
        Osi.CharacterRemoveTalent(charGUID,"InventoryAccess")
        Osi.ClearTag(charGUID,"InventoryAccess_Serp")
      end
    else
      SharedFns.AddTalent(charGUID,"InventoryAccess",false,"InventoryAccess_Serp") -- cheaper changing equipment during fight
    end
    if Osi.CharacterHasSkill(charGUID,"Target_LLDUMMY_TrainingDummy")==0 then
      Osi.CharacterAddSkill(charGUID,"Target_LLDUMMY_TrainingDummy")
    end
    SharedFns.ChangeBeastMaster(charGUID)
    
    if Osi.CharacterHasSkill(charGUID,"Target_Bless")==1 then
      if Osi.CharacterHasSkill(charGUID,"Target_Curse")==0 then
        Osi.CharacterAddSkill(charGUID,"Target_Curse")
      end
    elseif Osi.CharacterHasSkill(charGUID,"Target_Curse")==1 then
      if Osi.CharacterHasSkill(charGUID,"Target_Bless")==0 then
        Osi.CharacterAddSkill(charGUID,"Target_Bless")
      end
    end
    
    if Osi.CharacterHasSkill(charGUID,"Target_BanishOwnSummon_Serp")==0 and Osi.CharacterGetAbility(charGUID,"Summoning")>=1 then
      Osi.CharacterAddSkill(charGUID,"Target_BanishOwnSummon_Serp")
    end
    
    AdjustLeaderLeadership(charGUID,new)
    
  end
  
  -- Immortal_Segeant_Redux and Gwydian
  for _,charGUID in ipairs(SharedFns.MakeImmortalcharGUIDs) do
    Osi.CharacterSetImmortal(charGUID,1)
  end
  
end


HealNPCIfBelow = 0

-- already made sure it only forwards units, not items
SharedFns.OnUnitCombatEntered = function(_charGUID,combatID)
  local charGUID,char = UnifycharGuid(_charGUID)
  Ext.Print("SmallChanges_Serp: OnUnitCombatEntered ",charGUID,_charGUID)
  
  if HealNPCIfBelow>0 then
    -- Full Heal of NPCS
    SharedFns.DoHeal(charGUID,false,true,HealNPCIfBelow,100,char)
  end
  
  -- Immortal_Segeant_Redux and Gwydian
  if SharedFns.table_contains_value(SharedFns.MakeImmortalcharGUIDs,charGUID) then
    if SharedFns.IsPlayerEnemy(charGUID) then
      Osi.CharacterSetImmortal(charGUID,0)
    elseif SharedFns.IsPlayerAlly(charGUID) then
      Osi.CharacterSetImmortal(charGUID,1)
    end
  end
  
end

-- also called for summons!
SharedFns.OnCharacterJoinedParty = function(_charGUID)
  local charGUID,char = UnifycharGuid(_charGUID)
  Ext.Print("CharacterJoinedParty",charGUID)
  if SharedFns.IsPlayerMainChar(charGUID) then
    local modsettings = Mods and Mods.LeaderLib and Mods.LeaderLib.SettingsManager and Mods.LeaderLib.SettingsManager.GetMod(ModuleUUID)
    if modsettings then
      if modsettings.Global:GetVariable("AddFreeEquipTalent", 1)==1 then
        SharedFns.AddTalent(charGUID,"InventoryAccess",false,"InventoryAccess_Serp") -- cheaper changing equipment during fight
      end
    else
      SharedFns.AddTalent(charGUID,"InventoryAccess",false,"InventoryAccess_Serp") -- cheaper changing equipment during fight
    end
    if Osi.CharacterHasSkill(charGUID,"Target_BanishOwnSummon_Serp")==0 and Osi.CharacterGetAbility(charGUID,"Summoning")>=1 then
      Osi.CharacterAddSkill(charGUID,"Target_BanishOwnSummon_Serp")
    end
  elseif Osi.CharacterIsSummon(charGUID)==1 then -- char.Summon does not work, is false for all summons..
    if Osi.CharacterHasSkill(charGUID,"Shout_BanishSelf")==0 then
      Osi.CharacterAddSkill(charGUID,"Shout_BanishSelf")
    end -- make sure its added to skillbar for summons
    if Osi.CharacterIsPlayer(charGUID) and Osi.NRD_SkillBarFindSkill(charGUID,"Shout_BanishSelf")==nil then -- sometimes it is not added to hotbar for summons
      for i=0,40 do
        if Osi.NRD_SkillBarGetSkill(charGUID,i)==nil then
          Osi.NRD_SkillBarSetSkill(charGUID,i,"Shout_BanishSelf")
          break
        end
      end
    end
  end
  AdjustLeaderLeadership(charGUID)
end
-- Ext.Stats.EnumLabelToIndex("AbilityType","RangerLore")
-- Ext.Stats.EnumIndexToLabel("AbilityType",2)
-- (CHARACTERGUID)_Character, (STRING)_Ability, (INTEGER)_OldBaseValue, (INTEGER)_NewBaseValue)
-- Is not called for changes by equipment
SharedFns.OnCharacterBaseAbilityChanged = function(charGUID,ability,old,new)
  -- local ability = Ext.Stats.EnumIndexToLabel("AbilityType",ability) # ist schon string
  if ability=="Summoning" then
    SharedFns.ChangeBeastMaster(charGUID)
  elseif ability=="Leadership" then
    AdjustLeaderLeadership(charGUID,new)
  end
end

SharedFns.OnItemEquipped = function(item,charGUID)
  SharedFns.ChangeBeastMaster(charGUID)
  AdjustLeaderLeadership(charGUID,new)
end
SharedFns.OnItemUnEquipped = function(item,charGUID)
  SharedFns.ChangeBeastMaster(charGUID)
  AdjustLeaderLeadership(charGUID,new)
end
SharedFns.OnCharacterResurrected = function(charGUID)
  AdjustLeaderLeadership(charGUID)
  SharedFns.ChangeBeastMaster(charGUID)
  -- print("OnCharacterResurrected",charGUID,Osi.CharacterGetHitpointsPercentage(charGUID))
end

SharedFns.OnCharacterLeftParty = function(_charGUID)
  -- local charGUID,char = UnifycharGuid(_charGUID)
end

SharedFns.OnCharacterLeveledUp = function(_charGUID)
  -- local charGUID,char = UnifycharGuid(_charGUID)
end

-- Learn Bless and Curse
SharedFns.OnCharacterLearnedSkill = function(_charGUID,skill)
  local charGUID,char = UnifycharGuid(_charGUID)
  if skill=="Target_Bless" then
    if Osi.CharacterHasSkill(charGUID,"Target_Curse")==0 then
      Osi.CharacterAddSkill(charGUID,"Target_Curse")
    end
  elseif skill=="Target_Curse" then
    if Osi.CharacterHasSkill(charGUID,"Target_Bless")==0 then
      Osi.CharacterAddSkill(charGUID,"Target_Bless")
    end
  end
end






SharedFns.OnObjectTurnStarted = function(_charGUID)
  -- local charGUID,char = UnifycharGuid(_charGUID)
end
-- Also called for standing in surface, cause ist verursacher charGUID und bei surface der dem das surface gehört, bzw. der es erzeugt hat. 
-- In surface hin und her gehen triggert es nicht erneut (wie der surface schaden), triggert auch nur einmal pro sekunde oderso, dh. wenn surface schnell gewechselt wird, triggert es für eins davon garnicht, aber wir nehmen auch OnObjectTurnStarted dazu, dann passt das
SharedFns.OnCharacterStatusApplied = function(_charGUID, status, cause)
  local charGUID,char = UnifycharGuid(_charGUID)
  if status=="LEADERSHIP" then
    AdjustLeaderLeadership(charGUID)
  end
end
SharedFns.OnCharacterStatusRemoved = function(_charGUID, status, nilSource)
  local charGUID,char = UnifycharGuid(_charGUID)
  if status=="CHARMED" or status=="CHICKEN" then -- trigger Perseverance for more stati
    Osi.ApplyStatus(charGUID,"POST_MAGIC_CONTROL",0,1)
  elseif status=="SLEEPING" or status=="CRIPPLED" then
    Osi.ApplyStatus(charGUID,"POST_PHYS_CONTROL",0,1)
  end
end
-- ####################################################

if Ext.IsServer() then
  -- UndeadFoodFix: In vanilla undead do not get the food buff, if the healing of food damages them.
   -- this fix makes sure to grant them the buff while getting damage
  ---- Full credit to LaughingLeader UndeadFoodFix, copy pasted from VanillaPlus Mod
  LastPotion = {}
  Ext.RegisterOsirisListener("CanUseItem", 3, "after", function(targetId, itemId, request)
      local item = Ext.GetItem(itemId)
      if item and NRD_StatGetType(item.StatsId) == "Potion" then
          LastPotion[GetUUID(targetId)] = item.StatsId
      end
  end)
  Ext.RegisterOsirisListener("NRD_OnStatusAttempt", 4, "after", function(targetId, statusId, handle, source)
      if statusId == "CONSUME" then
          local target = Ext.Entity.GetGameObject(targetId)
          local statsId = target and LastPotion[target.MyGuid]
          if statsId then
              LastPotion[target.MyGuid] = nil
              local stat = Ext.Stats.Get(statsId)
              local duration = stat and stat.Duration or 0
              if duration > 0 and (target:HasTag("UNDEAD") or target.Stats.TALENT_Zombie) then
                  local status = Ext.Entity.GetStatus(target.MyGuid, handle)
                  if status.LifeTime == 0 then
                      duration = math.ceil(duration * 6)
                      status.LifeTime = duration
                      status.CurrentLifeTime = duration
                  end
              end
          end
      end
  end)
  
  
end


-- ###############################

-- Button SUCKS, using slider with 0/1 instead in server script

-- LaderLib Modsettings Button (Button is only Client!)
-- https://github.com/LaughingLeader-DOS2-Mods/LeaderLib/wiki/Mod-Settings#buttons
-- local _ISCLIENT = Ext.IsClient()
-- function EnableDisable_Indomitable()
  -- if _ISCLIENT then
		-- Ext.Net.PostMessageToServer("EnableDisable_Indomitable_ModSettingsSerp", "")
	-- else
    -- local players = SharedFns.GetAllPlayerChars()
    -- for _,charGUID in ipairs(players) do
      -- if Osi.NRD_CharacterIsTalentDisabled(charGUID,"Indomitable")==0 then
        -- Ext.Print("SmallChanges_Serp: Disable Talent Indomitable",charGUID)
        -- Osi.NRD_CharacterDisableTalent(charGUID,"Indomitable", 1)
        -- Osi.CharacterAddAttribute(charGUID, "Dummy", 0) -- sync
      -- else
        -- Ext.Print("SmallChanges_Serp: Enable Talent Indomitable",charGUID)
        -- Osi.NRD_CharacterDisableTalent(charGUID,"Indomitable", 0)
        -- Osi.CharacterAddAttribute(charGUID, "Dummy", 0) -- sync
      -- end
    -- end
	-- end
-- end
-- if not _ISCLIENT then
	-- Ext.RegisterNetListener("EnableDisable_Indomitable_ModSettingsSerp", function (channel, payload, user)
		-- EnableDisable_Indomitable()
	-- end)
-- end


-- ################################################
-- ################################################

-- console testing

-- to make the extender show the console when starting the game: open (or create) a OsirisExtenderSettings.json in the game installation folder (where you also put the extender dll) and put into it:
-- {
  -- "CreateConsole": true
-- }
-- and save the file. Now when you start the game, the console should pop up in another window. When you loaded the savegame, open the console, hit Enter one time and copy paste this into it and hit enter:

-- in console you can enter lua commands and:
-- client  (swtich to client execution)
-- server
-- exit


-- change sympathy from one char toward host to 100:
-- CharacterSetRelationIndivFactionToIndivFaction(Osi.CharacterGetHostCharacter(),"S_RC_BF_CorneredSourcerer_Sourcerer_b201a72c-8ead-4bbf-8612-fcd8c0944e52",100)
-- eg Hannag in the fight against magisters turning hostile to you because magister got too near...
-- ok does not help since she kills herself... solution: keep talking to her active while fighting the magisters with your other chars..

Ext.IO.AddPathOverride("Mods/DivinityOrigins_1301db3d-1f54-4e98-9be5-5094030916e4/Story/RawFiles/Goals/RC_BF_CorneredSourcerer.txt", "Mods/SmallChanges_Serp/Story/RawFiles/RC_BF_CorneredSourcerer_Serp.txt")



-- _C() ist kurzform für Ext.Entity.GetCharacter(Osi.CharacterGetHostCharacter())
-- _D() für dump table


-- Osi.ItemTemplateAddTo("37535d5c-3262-4d2d-bcbc-c940e33ec2ca",Osi.CharacterGetHostCharacter(),1,1)
-- Osi.ItemTemplateAddTo("3b5c5a91-00ab-4a86-bc30-b59e14951163",Osi.CharacterGetHostCharacter(),1,1)
-- Osi.ItemTemplateAddTo("1bf8d23b-4f71-4e2b-ab26-8dc179968f0b",Osi.CharacterGetHostCharacter(),1,1)
-- Osi.ItemTemplateAddTo("fa60597a-4853-4556-92a5-e4168d3e36bb",Osi.CharacterGetHostCharacter(),1,1)
-- Osi.ItemTemplateAddTo("eda48b44-7f26-4922-84bf-85725ef067c1",Osi.CharacterGetHostCharacter(),1,1)
-- Osi.ItemTemplateAddTo("84ce1dfa-12b1-4b37-8907-aa7301f1edbf",Osi.CharacterGetHostCharacter(),1,1)

-- Osi.CharacterLevelUpTo(Osi.CharacterGetHostCharacter(),20)
  -- Osi.CharacterAddSkill(Osi.CharacterGetHostCharacter(),"Shout_BreakTheShackles")
  -- Osi.CharacterAddSkill(Osi.CharacterGetHostCharacter(),"Shout_BarbedCoat_SkillCol")
  -- Osi.CharacterAddSkill(Osi.CharacterGetHostCharacter(),"Shout_ElementalTortoise_SkillCol")

-- Osi.ApplyStatus(Osi.CharacterGetHostCharacter(),"INFECTIOUS_DISEASED",12,1)


-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").Stats.OffHandWeapon)
-- Ext.Print(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").Stats:GetItemBySlot("Shield").WeaponType)
-- Ext.Print(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").WorldPos)
-- local x,y,z=table.unpack(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").WorldPos)

-- local x,y,z=table.unpack(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").WorldPos);CreateItemTemplateAtPosition("e6b01d1c-0358-444e-a8bc-2d00b0c30352",x,y,z)

-- local wguid = Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").Stats.MainWeapon.GameObject.MyGuid;
-- ItemAddDeltaModifier("a1dac5a6-2cce-41c3-b67d-1b19e5a04eb8","Boost_Weapon_Damage_Fire_Medium_Bow")

-- Ext.Print(Osi.CharacterIsControlled("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd"))
-- Ext.Print(Osi.CharacterIsControlled("Summons_Ward_Wood_fa993de4-1957-4bfd-812d-4e53ac00fb54"))
-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").PartyFollower)
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_a5be97c8-563d-4995-a326-77fb783c0c0d").PartyFollower)
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Ward_Wood_03cb8837-5d3c-4bee-abc1-fabbf836f73e").PartyFollower)
-- Ext.Print(Ext.NRD_CharacterSetPermanentBoostTalent)

-- Osi.ApplyStatus("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","VAMPIRISM",4,1)


-- Osi.CharacterAddTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","SurpriseAttack")
-- Osi.CharacterAddTalent("Summons_Incarnate_f54a7611-b46b-4bf5-837c-31d1815ae90a","Vitality")
-- Osi.CharacterAddTalent("S_FTJ_Brute_001_94131f94-2152-49f2-8ee2-9832263eec05","Vitality")
-- Osi.CharacterAddTalent("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f","Gladiator")
-- Osi.CharacterAddTalent("Humans_Hero_Female_7b6c1f26-fe4e-40bd-a5d0-e6ff58cef4fe","Gladiator")


-- Osi.CharacterAddTalent("S_FTJ_CourtRoomGuard_002_bb9fd6c4-4231-44ac-a24d-5955dc300147","QuickStep")
-- Osi.CharacterAddTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","Indomitable")
-- Osi.NRD_CharacterSetPermanentBoostTalent("S_FTJ_BeachVw_002_1832a661-0e21-421f-acaa-a7e66e813b14","Indomitable",1)
-- Osi.NRD_CharacterSetPermanentBoostTalent("S_FTJ_BeachVw_001_08348b3a-bded-4811-92ce-f127aa4310e0","Indomitable",1)
-- Osi.NRD_CharacterSetPermanentBoostTalent("S_FTJ_AlcovePrisoner_001_11cddbdf-40b8-4ce5-8ea8-e5f1ca8ac2e0","Indomitable",1)

-- Ext.Print(Osi.CharacterAddTalent)

-- Ext.Print(Osi.NRD_CharacterSetPermanentBoostTalent)
-- Osi.NRD_CharacterSetPermanentBoostTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","Zombie",0)
-- Osi.NRD_CharacterSetPermanentBoostTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","Zombie",1);Osi.NRD_CharacterSetPermanentBoostTalent("S_FTJ_BeachVw_001_08348b3a-bded-4811-92ce-f127aa4310e0","Zombie",1)
-- Osi.CharacterSetForceSynch("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",0)
-- Osi.CharacterSetForceSynch("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",1)
-- Osi.CharacterSetForceUpdate("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",1)

-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").PlayerCustomData.OwnerProfileID)
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_c9eac4b1-9391-4f12-b871-49db5c50239f").PlayerCustomData.OwnerProfileID)
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Ward_Wood_64018dfd-fd90-4004-bb6e-9ea3de017c50").PlayerCustomData.OwnerProfileID)
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_c9eac4b1-9391-4f12-b871-49db5c50239f").PlayerCustomData.AiPersonality)
-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").PlayerCustomData.AiPersonality)
-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").PlayerCustomData.Name)
-- Ext.Print(Ext.Entity.GetCharacter("Summons_Incarnate_c9eac4b1-9391-4f12-b871-49db5c50239f").PlayerCustomData.Name)
-- Ext.Print(Ext.Entity.GetCharacter("S_FTJ_BeachVw_002_1832a661-0e21-421f-acaa-a7e66e813b14").PlayerCustomData.Name)

-- print(Osi.GetSurfaceGroundAt("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd"))
-- print(Osi.GetSurfaceCloudAt("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd"))

-- Osi.NRD_PlayerSetBaseTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd", "AttackOfOpportunity", 1) funzt auf player charactere, aber da sieht man Talent erst bei reload der UI/des savegames. und obwohl es "Base" heißt, kann man es dennoch in resepc entfernen
-- Osi.NRD_CharacterSetPermanentBoostTalent("S_FTJ_BeachVw_001_08348b3a-bded-4811-92ce-f127aa4310e0", "Zombie", 1)
-- Osi.NRD_CharacterSetPermanentBoostTalent("S_FTJ_BeachVw_002_1832a661-0e21-421f-acaa-a7e66e813b14", "Zombie", 1)
-- Osi.NRD_CharacterDisableTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd", "QuickStep", 1) disabled (nach save+load,bzw client) und ist dann auch nicht mehr wählbar und nicht aktiv
-- local _players = Osi.DB_IsPlayer:Get(nil);for _,tupl in ipairs(_players) do local charGUID = tupl[1];Osi.SetTag(charGUID,"QuickStepForFree_Serp");end
-- local _players = Osi.DB_IsPlayer:Get(nil);for _,tupl in ipairs(_players) do local charGUID = tupl[1];Ext.Print(Osi.IsTagged(charGUID,"QuickStepForFree_Serp"));end

-- CHARACTERGUID_S_Player_Lohse_bb932b13-8ebf-4ab4-aac0-83e6924e4295
-- S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb
-- CHARACTERGUID_S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f
-- CHARACTERGUID_S_Player_Sebille_c8d55eaf-e4eb-466a-8f0d-6a9447b5b24c


-- Osi.CharacterLevelUpTo("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",20)
-- Osi.CharacterLevelUpTo("Humans_Hero_Female_7b6c1f26-fe4e-40bd-a5d0-e6ff58cef4fe",20)
-- Osi.CharacterLevelUpTo("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f",20)
-- Osi.CharacterAddAbilityPoint("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",100)
-- Osi.CharacterAddAbilityPoint("Humans_Hero_Female_7b6c1f26-fe4e-40bd-a5d0-e6ff58cef4fe",100)
-- Osi.CharacterAddAbilityPoint("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb",100)

-- Osi.CharacterAddSkill("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","Target_Custom_MaddeningSongSpell")
-- Osi.CharacterAddSkill("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb","Target_MidnightOilPlayer")
-- Osi.CharacterAddSkill("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb","Target_IceInfusion_Normal")

-- print(Osi.CharacterHasTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","BeastMaster"))
-- print(Osi.CharacterHasTalent("Humans_Hero_Female_7b6c1f26-fe4e-40bd-a5d0-e6ff58cef4fe","BeastMaster"))
-- print(Osi.CharacterHasTalent("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f","BeastMaster"))
-- Osi.CharacterRemoveTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","BeastMaster")

-- Osi.CharacterAddTalent("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f", "BeastMaster")
 -- print(Osi.CharacterHasTalent("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f","BeastMaster"))
-- Osi.CharacterRemoveTalent("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f","BeastMaster")

-- Osi.NRD_CharacterSetPermanentBoostTalent("S_Player_RedPrince_a26a1efb-cdc8-4cf3-a7b2-b2f9544add6f","BeastMaster",1)
-- Osi.NRD_CharacterSetPermanentBoostTalent("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","BeastMaster",1)

-- Ext.Print(Ext.Entity.GetCharacter("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd").Stats.TALENT_BeastMaster)

-- print(Osi.NRD_CharacterGetPermanentBoostInt("Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd","BeastMaster")) --[in](CHARACTERGUID)_Character, [in](STRING)_Stat, [out](INTEGER)_Value) 

-- Osi.CharacterStatusText("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb","test")

-- Osi.CharacterAddSkill("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb","Teleportation_ResurrectSkillCast")
-- Osi.CharacterAddSkill("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb","Projectile_LaunchOilBlob")


-- local SkillbookTemplates = Mods.EpipEncounters.Epip.GetFeature("SkillbookTemplates"); Osi.ItemTemplateAddTo(SkillbookTemplates.GetForSkill("Target_MutePlayer")[1],"Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",1,1)
-- Osi.ItemTemplateAddTo("45c5bf29-71bc-482f-b371-113717fd223e","Elves_Hero_Female_c451954c-73bf-46ce-a1d1-caa9bbdc3cfd",1,1)



-- Revert the SummoningTweaks Mod MaxSummons changes, which stay active in save even if the mod was disabled:
-- local players = SharedFns.GetAllPlayerChars()
-- for _,_charGUID in ipairs(players) do
  -- local charGUID,char = UnifycharGuid(_charGUID)
  -- char.Stats.DynamicStats[2].MaxSummons = 0 -- is an extra value, so must be 0 to get default
  -- Osi.CharacterAddAttribute(charGUID, "Dummy", 0)
-- end



-- local tablestring = "{"
-- for status,entries in pairs(engineStatuses) do
  -- if next(entries) then
    -- tablestring = tablestring..status.."={"
    -- for k,v in pairs(entries) do
      -- tablestring = tablestring..tostring(k).."='"..tostring(v).."',"
    -- end
    -- tablestring = tablestring.."},"
  -- end
-- end
-- tablestring = tablestring.."}"


-- for k,v in pairs(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").SkillManager) do print(k,v) end

-- print(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").Stats.CurrentArmor)

-- Ext.Stats.Get("Player_Fane").Movement=750;Ext.Stats.Sync("Player_Fane",false)
-- print(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").RunSpeedOverride)
-- Ext.Print(Ext.Entity.GetCharacter("S_Player_Fane_02a77f1f-872b-49ca-91ab-32098c443beb").Stats.DynamicStats[1].Movement)


-- loop over all status of a player:
-- char.StatusMachine.Statuses
-- [{
                -- "ApplyStatusOnTick" : "",
                -- "BringIntoCombat" : false,
                -- "CanEnterChance" : 100,
                -- "Channeled" : false,
                -- "CleansedByHandle" : "userdata: 0000000000000000",
                -- "CurrentLifeTime" : -1.0,
                -- "DamageSourceType" : "StatusEnter",
                -- "EffectTime" : 0.0,
                -- "Flags0" :
                -- [
                        -- "Influence",
                        -- "IsLifeTimeSet"
                -- ],
                -- "Flags1" : [],
                -- "Flags2" :
                -- [
                        -- "Started"
                -- ],
                -- "ForceFailStatus" : false,
                -- "ForceStatus" : false,
                -- "HealEffectOverride" : "Unknown4",
                -- "Influence" : true,
                -- "InitiateCombat" : false,
                -- "IsFromItem" : false,
                -- "IsHostileAct" : false,
                -- "IsInvulnerable" : false,
                -- "IsLifeTimeSet" : true,
                -- "IsOnSourceSurface" : false,
                -- "IsResistingDeath" : false,
                -- "ItemHandles" : [],
                -- "Items" : [],
                -- "KeepAlive" : false,
                -- "LifeTime" : -1.0,
                -- "LoseControl" : false,
                -- "NetID" : 131086,
                -- "OriginalWeaponStatsId" : "",
                -- "OverrideWeaponHandle" : "userdata: 0000000000000000",
                -- "OverrideWeaponStatsId" : "",
                -- "OwnerHandle" : "userdata: 0DC00002000003DF",
                -- "Poisoned" : false,
                -- "RequestClientSync" : false,
                -- "RequestClientSync2" : false,
                -- "RequestDelete" : false,
                -- "RequestDeleteAtTurnEnd" : false,
                -- "ResetAllCooldowns" : false,
                -- "ResetCooldownsAbilities" : [],
                -- "ResetOncePerCombat" : false,
                -- "SavingThrow" : 0,
                -- "ScaleWithVitality" : false,
                -- "Skill" : [],
                -- "SourceDirection" :
                -- [
                        -- 0.0,
                        -- 1.0,
                        -- 0.0
                -- ],
                -- "StackId" : "Leadership",
                -- "StartTime" : 378.29385555256158,
                -- "StartTimer" : 0.0,
                -- "Started" : true,
                -- "StatsId" : "SKILLBOOST_Leadership",
                -- "StatsIds" :
                -- [
                        -- {
                                -- "StatsId" : "SKILLBOOST_Leadership",
                                -- "Turn" : 0
                        -- }
                -- ],
                -- "StatsMultiplier" : 6.0,
                -- "StatusHandle" : "userdata: 0000000100000004",
                -- "StatusId" : "LEADERSHIP",
                -- "StatusOwner" : [],
                -- "StatusSourceHandle" : "userdata: 0DC000020000006E",
                -- "StatusType" : "LEADERSHIP",
                -- "Strength" : 2.0,
                -- "SurfaceChanges" : [],
                -- "TargetHandle" : "userdata: 0DC00002000003DF",
                -- "Turn" : 70,
                -- "TurnTimer" : 1.3760658502578735
        -- }
-- ]

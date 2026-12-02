
-- give everyone, also npcs (when they enter combat) the cat jump

AddForPlayer = 1
AddForNPC = 1
AddForSummons = 1
local jumpSkill = "Projectile_CatFlight_Serp"

local function RegisterProtectedOsirisListener(event, arity, state, callback)
	Ext.Osiris.RegisterListener(event, arity, state, function(...)
		if Ext.Server.GetGameState() == "Running" then
			local b,err = xpcall(callback, debug.traceback, ...)
			if not b then
				Ext.PrintError(err)
			end
		end
	end)
end

-- returns the first key from table with value x
local function table_contains_value(tbl, x)
  for k,v in pairs(tbl) do
    if v == x then 
      return k -- also 0 is considered true in lua. and false/nil wont be used as key for sure. so its fine to return k here
    end
  end
  return false
end


local function GetAllPlayerChars()
  local _players = Osi.DB_IsPlayer:Get(nil) -- Will return a list of tuples of all player characters
  local players = {}
  for _,tupl in ipairs(_players) do
    local charGUID = tupl[1]
    table.insert(players,charGUID)
  end
  return players
end
local function IsPlayerMainChar(charGUID)
  local players = GetAllPlayerChars()
  return table_contains_value(players,charGUID)
end

local function GiveRemoveJump(charGUID,isMainCharacter)
  if isMainCharacter==nil then
    isMainCharacter = IsPlayerMainChar(charGUID)
  end
  local isPlayerControlled = Osi.CharacterIsPlayer(charGUID)==1
  local add = true
  if isMainCharacter then
    add = AddForPlayer==1
  elseif isPlayerControlled then -- includes everything controllable by player
    add = AddForSummons==1
  else
    add = AddForNPC==1
  end
  -- Ext.Print("SmallJump_Serp, GiveRemoveJump:",charGUID,add,AddForPlayer,AddForSummons,AddForNPC)
  if add then
    if Osi.CharacterHasSkill(charGUID,jumpSkill)==0 then
      Osi.CharacterAddSkill(charGUID,jumpSkill)
    end
    -- for whatever reason we get the error: dse::esv::func::GetSkillBar(): Character 'Summons_Incarnate_0d0ae287-0282-4331-b39f-6ead62abe911' has no skill bar!
     -- but still it works, so obviously it has a skillbar.. so just keep it like this
    -- Ext.Print("SmallJump_Serp NRD_SkillBarFindSkill",charGUID,Osi.NRD_SkillBarFindSkill(charGUID,"Projectile_CatFlight_Serp"),NRD_SkillBarGetSkill(charGUID,0))
    if not isMainCharacter then -- dont add it to hotbar of player chars (so just summons)
      if isPlayerControlled and Osi.NRD_SkillBarFindSkill(charGUID,jumpSkill)==nil then -- sometimes it is not added to hotbar for summons
        for i=0,40 do
          if Osi.NRD_SkillBarGetSkill(charGUID,i)==nil and Osi.NRD_SkillBarGetItem(charGUID,i)==nil then
            -- Ext.Print("SmallJump_Serp, Add Jump to Hotbar Position",charGUID,i)
            Osi.NRD_SkillBarSetSkill(charGUID,i,jumpSkill)
            break
          end
        end
      end
    end
  else
    if Osi.CharacterHasSkill(charGUID,jumpSkill)==1 then
      Osi.CharacterRemoveSkill(charGUID,jumpSkill)
    end
  end
  
  
end

local function RefreshJumpSkills()
  local updated = {}
  local function UpdateCharacter(charGUID,isMainCharacter)
    if Osi.ObjectIsCharacter(charGUID)==1 then
      local uuid = Osi.GetUUID(charGUID)
      if uuid and not updated[uuid] then
        updated[uuid] = true
        GiveRemoveJump(charGUID,isMainCharacter)
      end
    end
  end

  for _,charGUID in ipairs(GetAllPlayerChars()) do
    UpdateCharacter(charGUID,true)
  end
  for _,entry in ipairs(Osi.DB_CombatCharacters:Get(nil,nil)) do
    UpdateCharacter(entry[1],false)
  end
  -- Also refresh loaded summons and characters still carrying the skill from an earlier fight.
  if Ext.Entity.GetCurrentLevel() then
    for _,charGUID in ipairs(Ext.Entity.GetAllCharacterGuids()) do
      if Osi.CharacterHasSkill(charGUID,jumpSkill)==1
        or (Osi.CharacterIsPlayer(charGUID)==1 and Osi.ObjectIsOnStage(charGUID)==1 and Osi.CharacterIsDead(charGUID)==0) then
        UpdateCharacter(charGUID,false)
      end
    end
  end
end

RegisterProtectedOsirisListener("SavegameLoaded", 4, "after", function()
  RefreshJumpSkills()
end)

RegisterProtectedOsirisListener("CharacterJoinedParty", 1, "after", function(charGUID)
  if Osi.ObjectIsCharacter(charGUID)==1 then -- [in](GUIDSTRING)_Object, [out](INTEGER)_Bool 
    GiveRemoveJump(charGUID)
  end
end)

-- (GUIDSTRING)_Object, (INTEGER)_CombatID 
RegisterProtectedOsirisListener("ObjectEnteredCombat", 2, "after", function(charGUID, combatID)
  -- Ext.Print("ObjectEnteredCombat: ",charGUID)
  if Osi.ObjectIsCharacter(charGUID)==1 then -- [in](GUIDSTRING)_Object, [out](INTEGER)_Bool 
    GiveRemoveJump(charGUID)
  end
end)



-- ######################################

-- LeaderLib Settings
Ext.Events.SessionLoaded:Subscribe(function (ev)
  if Mods.LeaderLib then -- LeaderLib (outside of SessionLoaded it is nil if LeaderLib is not loaded first..)
    
    -- also called on game load with current settings
    Mods.LeaderLib.Events.ModSettingsChanged:Subscribe(function (e)
      print("SmallJump_Serp: ModSettingsChanged",e.ID,e.Value)
      local stats = Ext.Stats.Get("Projectile_CatFlight_Serp")
      if e.ID=="Cooldown" then
        stats.Cooldown = e.Value
        Ext.Stats.Sync("Projectile_CatFlight_Serp",false)
      elseif e.ID=="TargetRadius" then
        stats.TargetRadius = e.Value
        Ext.Stats.Sync("Projectile_CatFlight_Serp",false)
      elseif e.ID=="ActionPoints" then
        stats.ActionPoints = e.Value
        Ext.Stats.Sync("Projectile_CatFlight_Serp",false)
      elseif e.ID=="AddForSummons" then
        AddForSummons = e.Value
        RefreshJumpSkills()
      elseif e.ID=="AddForNPC" then
        AddForNPC = e.Value
        RefreshJumpSkills()
      elseif e.ID=="AddForPlayer" then
        AddForPlayer = e.Value
        RefreshJumpSkills()
      end
    end, {MatchArgs={ModuleUUID=ModuleUUID}})

  end
end)

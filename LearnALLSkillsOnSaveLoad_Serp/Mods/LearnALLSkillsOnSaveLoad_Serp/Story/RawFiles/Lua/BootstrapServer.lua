-- Learning too many skills at the time lags or might crash the game. So doing a fixed amount per Tick instead

local skillamount_pertick = 50
local learnTimer = "LearnALLSkillsOnSaveLoad_Serp_LearnNextXSkills"


local SkillsToLearn = {} -- will be filled below
local currentindex = {}

local function LearnNextXSkills(charGUID)
  local first = currentindex[charGUID]
  if not first then
    return
  end

  local last = math.min(first + skillamount_pertick - 1,#SkillsToLearn)
  for i=first,last do
    local skill = SkillsToLearn[i]
    if Osi.CharacterHasSkill(charGUID,skill)==0 then
      Osi.CharacterAddSkill(charGUID,skill)
    end
  end
  if last < #SkillsToLearn then
    currentindex[charGUID] = last + 1
    Osi.ProcObjectTimer(charGUID,learnTimer,500)
  else
    currentindex[charGUID] = nil
    Ext.Print("Done learning all skills")
  end
end

Ext.Osiris.RegisterListener("SavegameLoaded", 4, "after", function(major, minor, patch, build)
  if next(SkillsToLearn)==nil then
    for i,skill in pairs(Ext.Stats.GetStats("SkillData")) do
      table.insert(SkillsToLearn,skill)
    end
  end
  local _players = Osi.DB_IsPlayer:Get(nil) -- Will return a list of tuples of all player characters
  for _,tupl in ipairs(_players) do
    local charGUID = tupl[1]
    Osi.ProcObjectTimerCancel(charGUID,learnTimer)
    currentindex[charGUID] = 1
    LearnNextXSkills(charGUID)
  end
  
end)


Ext.Osiris.RegisterListener("ProcObjectTimerFinished", 2, "after", function(charGUID, event)
	if event == learnTimer then
		LearnNextXSkills(charGUID)
	end
end)

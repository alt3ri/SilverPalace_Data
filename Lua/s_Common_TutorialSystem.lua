local s_Common_TutorialSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ESPTutorialType = {NewPlayer = 1, Fight = 2}

function s_Common_TutorialSystem:OnConstruct(StateWaitingList)
  self.BattleMonsterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if self.BattleMonsterSystem == nil then
    _SP.Logger.LogWarn(string.format("s_Common_TutorialSystem:OnConstruct BattleMonsterSystem not found"))
  end
  self.bNewPlayer = false
  self.bNewFight = false
  self.bWarningRedConsumed = false
  self.bWarningYellowConsumed = false
  self.bWarningBlueConsumed = false
end

function s_Common_TutorialSystem:OnActive(...)
end

function s_Common_TutorialSystem:OnUnInitialize()
  self.BattleMonsterSystem = nil
  self.bNewPlayer = false
  self.bNewFight = false
  self.bWarningRedConsumed = false
  self.bWarningYellowConsumed = false
  self.bWarningBlueConsumed = false
end

function s_Common_TutorialSystem:IsSubModuleJumpTutorial()
  local aiModule = self.ParentSubModule:GetOtherSubModule("AITrainingSubModule")
  local autoFightModule = self.ParentSubModule:GetOtherSubModule("AutoFight")
  return nil ~= aiModule or nil ~= autoFightModule
end

function s_Common_TutorialSystem:SetIsNewTutorial(NewTutorial, TutorialType, bForce)
  if not bForce and self:IsSubModuleJumpTutorial() then
    return
  end
  if TutorialType == ESPTutorialType.NewPlayer then
    self.bNewPlayer = NewTutorial
  elseif TutorialType == ESPTutorialType.Fight then
    self.bNewFight = NewTutorial
  end
  if NewTutorial then
    self.bWarningRedConsumed = false
    self.bWarningYellowConsumed = false
    self.bWarningBlueConsumed = false
  end
end

function s_Common_TutorialSystem:IsNewTutorial(TutorialType)
  if TutorialType == ESPTutorialType.NewPlayer then
    return self.bNewPlayer
  elseif TutorialType == ESPTutorialType.Fight then
    return self.bNewFight
  end
  return false
end

function s_Common_TutorialSystem:GetIsWarningRed(TutorialType)
  if not self.BattleMonsterSystem or self.bWarningRedConsumed then
    return false
  end
  if not self:IsNewTutorial(TutorialType) then
    return false
  end
  local result = self.BattleMonsterSystem:GetIsWarningRed() or false
  if result then
    self.bWarningRedConsumed = true
  end
  return result
end

function s_Common_TutorialSystem:GetIsWarningYellow(TutorialType)
  if not self.BattleMonsterSystem or self.bWarningYellowConsumed then
    return false
  end
  if not self:IsNewTutorial(TutorialType) then
    return false
  end
  local result = self.BattleMonsterSystem:GetIsWarningYellow() or false
  if result then
    self.bWarningYellowConsumed = true
  end
  return result
end

function s_Common_TutorialSystem:GetIsWarningBlue(TutorialType)
  if not self.BattleMonsterSystem or self.bWarningBlueConsumed then
    return false
  end
  if not self:IsNewTutorial(TutorialType) then
    return false
  end
  local result = self.BattleMonsterSystem:GetIsWarningBlue() or false
  if result then
    self.bWarningBlueConsumed = true
  end
  return result
end

return s_Common_TutorialSystem

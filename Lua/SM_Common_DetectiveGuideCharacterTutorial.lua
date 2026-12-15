local SM_Common_DetectiveGuideCharacterTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_DetectiveGuideCharacterTutorial.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideCharacterTutorial/SMC_Common_DetectiveGuideCharacterTutorial"):New()
SM_Common_DetectiveGuideCharacterTutorial.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideCharacterTutorial/SL_Common_DetectiveGuideCharacterTutorial"):New()

function SM_Common_DetectiveGuideCharacterTutorial:OnConstruct()
  self:SetTabWidgetName("UMG_CharBattleTutorial_LevelTutorial")
end

function SM_Common_DetectiveGuideCharacterTutorial:OnInitialize()
end

function SM_Common_DetectiveGuideCharacterTutorial:OnUnInitialize()
end

function SM_Common_DetectiveGuideCharacterTutorial:OnTabInitialize()
  local System = self:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  if System then
    System:OnTabInitialize()
  end
end

function SM_Common_DetectiveGuideCharacterTutorial:OnTabUnInitialize()
  local System = self:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  if System then
    System:OnTabUnInitialize()
  end
end

function SM_Common_DetectiveGuideCharacterTutorial:GetDeActiveParams_CharacterTutorial()
  local System = self:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
  if System then
    return System:GetDeActiveParams()
  end
  return {}
end

function SM_Common_DetectiveGuideCharacterTutorial:OnTabActive(tab_current, tab_before)
  local DetectiveGuideModule = self:GetOtherSubModule("DetectiveGuide")
  if DetectiveGuideModule then
    local DetectiveGuideSystem = DetectiveGuideModule:GetSubModuleSystem("DetectiveGuide")
    if DetectiveGuideSystem.CurActiveParams and DetectiveGuideSystem.CurActiveParams.SystemJump and DetectiveGuideSystem.CurActiveParams.SystemJump.IntArgs and #DetectiveGuideSystem.CurActiveParams.SystemJump.IntArgs > 0 then
      local System = self:GetSubModuleSystem("DetectiveGuideCharacterTutorial")
      if System then
        System:SelectDungeonTypeInstBySystemFunctionID(DetectiveGuideSystem.CurActiveParams.SystemJump.IntArgs[1])
      end
    end
  end
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
  self:OnTabActiveFinish()
end

function SM_Common_DetectiveGuideCharacterTutorial:OnTabDeActive(tab_current, tab_next)
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

return SM_Common_DetectiveGuideCharacterTutorial

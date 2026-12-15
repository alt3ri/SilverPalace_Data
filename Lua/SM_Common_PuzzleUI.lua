local SM_Common_PuzzleUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_PuzzleUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PuzzleUI/SMC_Common_PuzzleUI"):New()
SM_Common_PuzzleUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_PuzzleUI/SL_Common_PuzzleUI"):New()

function SM_Common_PuzzleUI:OnInitialize(MainModuleConfig)
  self.PuzzleCountdownSystem = self:GetSubModuleSystem("PuzzleCountdown")
end

function SM_Common_PuzzleUI:OnUnInitialize()
end

function SM_Common_PuzzleUI:NeedAutoTickSystem()
  if self.PuzzleCountdownSystem then
    return self.PuzzleCountdownSystem.bIsShowCountdown
  end
  return false
end

function SM_Common_PuzzleUI:NeedAutoTickSubModule()
  return false
end

function SM_Common_PuzzleUI:RequestDynamicWidgetController(WidgetName, LuaObject, Callback, ...)
  local PuzzleUIMainSystem = self:GetSubModuleSystem("PuzzleUIMain")
  if PuzzleUIMainSystem then
    PuzzleUIMainSystem:RequestDynamicWidgetController(WidgetName, LuaObject, Callback, ...)
  end
end

return SM_Common_PuzzleUI

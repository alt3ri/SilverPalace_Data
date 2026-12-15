local s_DT_DTUI_DefeatedUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DT_DTUI_DefeatedUI:OnConstruct()
end

function s_DT_DTUI_DefeatedUI:OnInitialize()
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DTUI_Defeated,
    WidgetName = "UMG_DungeonTestUI_Defeated"
  })
end

function s_DT_DTUI_DefeatedUI:OnUnInitialize()
end

function s_DT_DTUI_DefeatedUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self._phase = Params.ActiveParams.DungeonTestUI_Defeated
  s_DT_DTUI_DefeatedUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_DefeatedUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._phase = nil
  s_DT_DTUI_DefeatedUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_DefeatedUI:OnRestart()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_DefeatedUI:OnRestart: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnRestart()
end

function s_DT_DTUI_DefeatedUI:OnSelectDungeon()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_DefeatedUI:OnSelectDungeon: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnSelectDungeon()
end

return s_DT_DTUI_DefeatedUI

local s_DT_DTUI_PauseUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_DT_DTUI_PauseUI:OnConstruct()
end

function s_DT_DTUI_PauseUI:OnInitialize()
  self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DTUI_Pause,
    WidgetName = "UMG_DungeonTestUI_Pause"
  })
end

function s_DT_DTUI_PauseUI:OnUnInitialize()
end

function s_DT_DTUI_PauseUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self._phase = Params.ActiveParams.DungeonTestUI_Pause
  s_DT_DTUI_PauseUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_PauseUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self._phase = nil
  s_DT_DTUI_PauseUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_DT_DTUI_PauseUI:OnContinue()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_PauseUI:OnContinue: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnContinue()
end

function s_DT_DTUI_PauseUI:OnRestart()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_PauseUI:OnRestart: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnRestart()
end

function s_DT_DTUI_PauseUI:OnSelectDungeon()
  if self._phase == nil then
    _SP.UIManager:ShowErrorPanel("s_DT_DTUI_PauseUI:OnSelectDungeon: Phase not found", debug.traceback())
    return false
  end
  return self._phase:OnSelectDungeon()
end

return s_DT_DTUI_PauseUI
